import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';

import '../auth/headers_provider.dart';
import '../auth/token_provider.dart';
import '../auth/token_refresher.dart';
import '../caching/network_caching_manager.dart';
import '../config/network_config.dart';
import '../config/ssl_configuration.dart';
import '../connectivity/connectivity_monitor.dart';
import '../interceptors/authorization_interceptor.dart';
import '../interceptors/cache_invalidation_interceptor.dart';
import '../interceptors/connectivity_interceptor.dart';
import '../interceptors/core_logger_interceptor.dart';
import '../interceptors/empty_stripping_interceptor.dart';
import '../interceptors/headers_interceptor.dart';
import '../interceptors/network_cache_interceptor.dart';
import '../interceptors/refresh_interceptor.dart';
import 'dio_ssl_adapter.dart';

/// Factory assembling a properly ordered [Dio] client with optional SSL pinning and plugins.
class DioFactory {
  const DioFactory();

  Dio create({
    required NetworkConfig config,
    SslConfiguration? sslConfiguration,
    ConnectivityMonitor? connectivityMonitor,
    LocaleManager? localeManager,
    HeadersProvider? headersProvider,
    TokenProvider? tokenProvider,
    TokenRefresher? tokenRefresher,
    Future<void> Function()? onRefreshFailed,
    GlobalErrorSender? globalErrorSender,
    NetworkCachingManager? cachingManager,
    bool stripEmptyJsonByDefault = false,
    List<Interceptor> extraInterceptors = const <Interceptor>[],
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        sendTimeout: config.sendTimeout,
        headers: Map<String, dynamic>.from(config.defaultHeaders),
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
    );

    if (sslConfiguration != null) {
      configureDioSsl(dio, sslConfiguration);
    }

    if (connectivityMonitor != null) {
      dio.interceptors.add(ConnectivityInterceptor(connectivityMonitor));
    }

    dio.interceptors.add(
      HeadersInterceptor(
        localeManager: localeManager,
        headersProvider: headersProvider,
      ),
    );

    if (tokenProvider != null) {
      dio.interceptors.add(AuthorizationInterceptor(tokenProvider));
    }

    dio.interceptors.add(
      EmptyStrippingInterceptor(stripByDefault: stripEmptyJsonByDefault),
    );

    if (cachingManager != null) {
      dio.interceptors.add(NetworkCacheInterceptor(cachingManager));
      dio.interceptors.add(CacheInvalidationInterceptor(cachingManager));
    }

    if (tokenRefresher != null) {
      dio.interceptors.add(
        RefreshInterceptor(
          dio: dio,
          tokenRefresher: tokenRefresher,
          onRefreshFailed: onRefreshFailed,
          globalErrorSender: globalErrorSender,
        ),
      );
    }

    if (extraInterceptors.isNotEmpty) {
      dio.interceptors.addAll(extraInterceptors);
    }

    if (config.enableLogging) {
      dio.interceptors.add(CoreLoggerInterceptor());
    }

    return dio;
  }
}
