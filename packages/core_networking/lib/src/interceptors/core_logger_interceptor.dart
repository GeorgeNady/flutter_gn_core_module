import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Structured logger interceptor that automatically redacts sensitive headers.
class CoreLoggerInterceptor extends Interceptor {
  CoreLoggerInterceptor({
    Logger? logger,
    this.redactedHeaders = const <String>{
      'authorization',
      'cookie',
      'x-api-key',
    },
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
