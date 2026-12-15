import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../models/network_error.dart';
import '../models/network_exception.dart';
import '../models/rest_result.dart';
import 'error_response_parser.dart';
import 'response_parser.dart';

/// Standard HTTP-compliant [ResponseParser] classifying Dio & parsing errors
/// into the sealed [NetworkError] hierarchy.
@LazySingleton(as: ResponseParser)
class DefaultResponseParser implements ResponseParser {
  const DefaultResponseParser(this._errorResponseParser);

  final ErrorResponseParser _errorResponseParser;

  @override
  RestResult<T> parseSuccess<T>({
    required int statusCode,
    required T data,
    Map<String, List<String>> headers = const <String, List<String>>{},
  }) =>
      RestResultSuccess<T>(
        code: statusCode,
        value: data,
        headers: headers,
      );

  @override
  RestResultFailure<T> parseFailure<T>(
    Object error, [
    StackTrace? stackTrace,
  ]) {
    if (error is DioException) {
      return _parseDioException<T>(error, stackTrace ?? error.stackTrace);
    }

    if (error is NetworkException) {
      return RestResultFailure<T>(
        error: _fromStatusCode(
          statusCode: error.statusCode,
          message: error.message,
          responseData: error.cause,
        ),
        statusCode: error.statusCode,
        stackTrace: stackTrace,
      );
    }

    if (error is FormatException || error is TypeError) {
      return RestResultFailure<T>(
        error: SerializationNetworkError(
          message: error.toString(),
          cause: error,
        ),
        stackTrace: stackTrace,
      );
    }

    return RestResultFailure<T>(
      error: UnknownNetworkError(
        message: error.toString(),
        cause: error,
      ),
      stackTrace: stackTrace,
    );
  }

  RestResultFailure<T> _parseDioException<T>(
    DioException exception,
    StackTrace? stackTrace,
  ) {
    final statusCode = exception.response?.statusCode;
    final responseData = exception.response?.data;

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return RestResultFailure<T>(
          error: TimeoutNetworkError(message: exception.message),
          statusCode: statusCode,
          stackTrace: stackTrace,
        );

      case DioExceptionType.cancel:
        return RestResultFailure<T>(
          error: CancelledNetworkError(message: exception.message),
          statusCode: statusCode,
          stackTrace: stackTrace,
        );

      case DioExceptionType.badCertificate:
        return RestResultFailure<T>(
          error: SslNetworkError(message: exception.message),
          statusCode: statusCode,
          stackTrace: stackTrace,
        );

      case DioExceptionType.connectionError:
        return RestResultFailure<T>(
          error: NoInternetNetworkError(message: exception.message),
          statusCode: statusCode,
          stackTrace: stackTrace,
        );

      case DioExceptionType.badResponse:
        return RestResultFailure<T>(
          error: _fromStatusCode(
            statusCode: statusCode,
            message: exception.message,
            responseData: responseData,
          ),
          statusCode: statusCode,
          stackTrace: stackTrace,
        );

      case DioExceptionType.unknown:
        final inner = exception.error;
        if (inner is FormatException || inner is TypeError) {
          return RestResultFailure<T>(
            error: SerializationNetworkError(
              message: inner.toString(),
              cause: inner,
            ),
            statusCode: statusCode,
            stackTrace: stackTrace,
          );
        }
        return RestResultFailure<T>(
          error: UnknownNetworkError(
            message: exception.message ?? inner?.toString(),
            cause: inner ?? exception,
          ),
          statusCode: statusCode,
          stackTrace: stackTrace,
        );
    }
  }

  NetworkError _fromStatusCode({
    required int? statusCode,
    required String? message,
    required dynamic responseData,
  }) {
    final parsed = _errorResponseParser.parseErrorResponse(
      statusCode: statusCode,
      responseData: responseData,
    );
    if (parsed != null) return parsed;

    if (statusCode == 0) {
      return NoInternetNetworkError(message: message);
    }
    if (statusCode != null && statusCode >= 500) {
      return ServerNetworkError(
        statusCode: statusCode,
        message: message,
        rawBody: responseData,
      );
    }
    if (statusCode != null && statusCode >= 400 && statusCode < 500) {
      return ClientNetworkError(
        statusCode: statusCode,
        message: message,
        rawBody: responseData,
      );
    }
    return UnknownNetworkError(message: message);
  }
}
