import 'package:core_screen_name_provider/core_screen_name_provider.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import '../auth/token_contracts.dart';
import '../caching/network_caching_manager.dart';
import '../enums/http_error_code.dart';

/// Short-circuits requests immediately when the device has no network connectivity.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._connectivityMonitor);

  final ConnectivityMonitor _connectivityMonitor;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!await _connectivityMonitor.isConnected) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const NetworkException(
            'No internet connection',
            statusCode: 0,
          ),
          message: 'No internet connection',
        ),
      );
      return;
    }
    handler.next(options);
  }
}

/// Injects standard headers (`Accept-Language`, `Screen-Name`) plus any custom app headers.
class HeadersInterceptor extends Interceptor {
  HeadersInterceptor({
    LocaleManager? localeManager,
    ScreenNameProvider? screenNameProvider,
    HeadersProvider? headersProvider,
  })  : _localeManager = localeManager,
        _screenNameProvider = screenNameProvider,
        _headersProvider = headersProvider;

  final LocaleManager? _localeManager;
  final ScreenNameProvider? _screenNameProvider;
  final HeadersProvider? _headersProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_localeManager != null) {
      options.headers.putIfAbsent(
        ApiHeaderKey.acceptLanguage,
        () => _localeManager.languageCode,
      );
    }

    final screenName = _screenNameProvider?.getCurrentScreenName();
    if (screenName != null && screenName.isNotEmpty) {
      options.headers.putIfAbsent(ApiHeaderKey.screenName, () => screenName);
    }

    if (_headersProvider != null) {
      final customHeaders = await _headersProvider.buildHeaders(options);
      options.headers.addAll(customHeaders);
    }

    handler.next(options);
  }
}

/// Attaches `Authorization: Bearer <token>` unless `NetworkRequestExtras.skipAuth` is `true`.
class AuthorizationInterceptor extends Interceptor {
  AuthorizationInterceptor(
    this._tokenProvider, {
    this.scheme = 'Bearer',
  });

  final TokenProvider _tokenProvider;
  final String scheme;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra[NetworkRequestExtras.skipAuth] == true;
    if (!skipAuth) {
      final token = await _tokenProvider.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers[ApiHeaderKey.authorization] = '$scheme $token';
      }
    }
    handler.next(options);
  }
}

/// Queued 401 token refresh interceptor that refreshes once and retries failed requests safely.
class RefreshInterceptor extends QueuedInterceptor {
  RefreshInterceptor({
    required Dio dio,
    required TokenRefresher tokenRefresher,
    this.scheme = 'Bearer',
    this.onRefreshFailed,
  })  : _dio = dio,
        _tokenRefresher = tokenRefresher;

  final Dio _dio;
  final TokenRefresher _tokenRefresher;
  final String scheme;
  final Future<void> Function()? onRefreshFailed;

  static const _retriedKey = '_core_refresh_retried';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra[_retriedKey] == true;
    final skipAuth =
        err.requestOptions.extra[NetworkRequestExtras.skipAuth] == true;

    if (statusCode != HttpErrorCode.unauthorized || alreadyRetried || skipAuth) {
      handler.next(err);
      return;
    }

    try {
      final newToken = await _tokenRefresher.refreshToken();
      if (newToken == null || newToken.isEmpty) {
        await onRefreshFailed?.call();
        handler.next(err);
        return;
      }

      final requestOptions = err.requestOptions;
      requestOptions.headers[ApiHeaderKey.authorization] = '$scheme $newToken';
      requestOptions.extra[_retriedKey] = true;

      final response = await _dio.fetch<dynamic>(requestOptions);
      handler.resolve(response);
    } catch (_) {
      await onRefreshFailed?.call();
      handler.next(err);
    }
  }
}

/// Strips empty string values from outgoing JSON request bodies when enabled.
class EmptyStrippingInterceptor extends Interceptor {
  EmptyStrippingInterceptor({
    EmptyJsonValueStripper? stripper,
    this.stripByDefault = false,
  }) : _stripper = stripper ?? const EmptyJsonValueStripper();

  final EmptyJsonValueStripper _stripper;
  final bool stripByDefault;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final shouldStrip =
        options.extra[NetworkRequestExtras.stripEmptyJson] as bool? ??
            stripByDefault;
    if (shouldStrip && (options.data is Map || options.data is List)) {
      options.data = _stripper.strip(options.data);
    }
    handler.next(options);
  }
}

/// Serves and populates cached GET responses when [NetworkCachePolicy] is set on `options.extra`.
class NetworkCacheInterceptor extends Interceptor {
  NetworkCacheInterceptor(this._cacheManager);

  final NetworkCachingManager _cacheManager;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final policy = options.extra[NetworkRequestExtras.cachePolicy];
    if (policy is! NetworkCachePolicy ||
        options.method.toUpperCase() != 'GET' ||
        policy.forceRefresh) {
      handler.next(options);
      return;
    }

    final key = NetworkCachingManagerImpl.buildCacheKey(
      method: options.method,
      uri: options.uri,
    );
    final cached = await _cacheManager.get(key);
    if (cached != null) {
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          data: cached,
          statusCode: 200,
        ),
      );
      return;
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final policy = response.requestOptions.extra[NetworkRequestExtras.cachePolicy];
    if (policy is NetworkCachePolicy &&
        response.requestOptions.method.toUpperCase() == 'GET' &&
        (response.statusCode ?? 0) >= 200 &&
        (response.statusCode ?? 0) < 300) {
      final key = NetworkCachingManagerImpl.buildCacheKey(
        method: response.requestOptions.method,
        uri: response.requestOptions.uri,
      );
      await _cacheManager.put(
        cacheKey: key,
        data: response.data,
        ttl: policy.ttl,
        tags: policy.tags,
      );
    }
    handler.next(response);
  }
}

/// Invalidates tagged cache entries after successful mutating requests.
class CacheInvalidationInterceptor extends Interceptor {
  CacheInvalidationInterceptor(this._cacheManager);

  final NetworkCachingManager _cacheManager;

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final rawTags =
        response.requestOptions.extra[NetworkRequestExtras.invalidateCacheTags];
    if (rawTags is Iterable<String>) {
      await _cacheManager.invalidateTags(rawTags);
    }
    handler.next(response);
  }
}

/// Structured logger interceptor that automatically redacts sensitive headers.
class CoreLoggerInterceptor extends Interceptor {
  CoreLoggerInterceptor({
    Logger? logger,
    this.redactedHeaders = const <String>{'authorization', 'cookie', 'x-api-key'},
  }) : _logger = logger ?? Logger(printer: PrettyPrinter(methodCount: 0));

  final Logger _logger;
  final Set<String> redactedHeaders;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final safeHeaders = options.headers.map((key, value) {
      final lower = key.toLowerCase();
      return MapEntry(key, redactedHeaders.contains(lower) ? '***' : value);
    });
    _logger.d('--> ${options.method} ${options.uri}\nHeaders: $safeHeaders');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.i(
      '<-- ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.e(
      '<-- ERROR ${err.response?.statusCode} ${err.requestOptions.method} '
      '${err.requestOptions.uri}: ${err.message}',
    );
    handler.next(err);
  }
}
