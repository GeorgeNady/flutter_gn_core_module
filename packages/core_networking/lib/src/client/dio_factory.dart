import 'package:core_configurations/core_configurations.dart';
import 'package:core_screen_name_provider/core_screen_name_provider.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';

import '../auth/token_contracts.dart';
import '../caching/network_caching_manager.dart';
import '../interceptors/network_interceptors.dart';

/// Factory that assembles a properly ordered [Dio] client from domain-agnostic configs & plugins.
class DioFactory {
  const DioFactory();

  Dio create({
    required NetworkConfig config,
    ConnectivityMonitor? connectivityMonitor,
    LocaleManager? localeManager,
    ScreenNameProvider? screenNameProvider,
    HeadersProvider? headersProvider,
    TokenProvider? tokenProvider,
    TokenRefresher? tokenRefresher,
    Future<void> Function()? onRefreshFailed,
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

    if (connectivityMonitor != null) {
      dio.interceptors.add(ConnectivityInterceptor(connectivityMonitor));
    }

    dio.interceptors.add(
      HeadersInterceptor(
        localeManager: localeManager,
        screenNameProvider: screenNameProvider,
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
