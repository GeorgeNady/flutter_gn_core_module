import 'dart:developer' as developer;

import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../config/network_config.dart';
import '../config/retry_config.dart';
import '../config/ssl_configuration.dart';
import '../interceptors/connectivity_interceptor.dart';
import '../interceptors/headers_interceptor.dart';
import '../interceptors/headers_provider.dart';
import 'dio_ssl_adapter.dart';

/// Factory assembling a properly ordered [Dio] client with optional SSL pinning,
/// connectivity checks, HTTP caching (`dio_cache_interceptor`), retry backoff
/// (`dio_smart_retry`), custom interceptors (such as app auth), and logging
/// (`pretty_dio_logger`).
class DioFactory {
  const DioFactory();

  Dio create({
    required NetworkConfig config,
    SslConfiguration? sslConfiguration,
    ConnectivityMonitor? connectivityMonitor,
    String? Function()? languageCodeProvider,
    HeadersProvider? headersProvider,
    CacheOptions? cacheOptions,
    RetryConfig? retryConfig,
    List<Interceptor> extraInterceptors = const <Interceptor>[],
    void Function(Object object)? logPrint,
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

    if (languageCodeProvider != null || headersProvider != null) {
      dio.interceptors.add(
        HeadersInterceptor(
          languageCodeProvider: languageCodeProvider,
          headersProvider: headersProvider,
        ),
      );
    }

    if (cacheOptions != null) {
      dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));
    }

    if (retryConfig != null) {
      dio.interceptors.add(
        RetryInterceptor(
          dio: dio,
          retries: retryConfig.retries,
          retryDelays: retryConfig.retryDelays,
          retryableExtraStatuses: retryConfig.retryableExtraStatuses,
          ignoreRetryEvaluatorExceptions:
              retryConfig.ignoreRetryEvaluatorExceptions,
          logPrint: logPrint != null ? (message) => logPrint(message) : null,
        ),
      );
    }

    if (extraInterceptors.isNotEmpty) {
      dio.interceptors.addAll(extraInterceptors);
    }

    if (config.enableLogging) {
      dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: config.logRequestHeader,
          requestBody: config.logRequestBody,
          responseHeader: config.logResponseHeader,
          responseBody: config.logResponseBody,
          logPrint: logPrint ?? _defaultLog,
        ),
      );
    }

    return dio;
  }

  static void _defaultLog(Object object) {
    developer.log(object.toString(), name: 'core_networking');
  }
}
