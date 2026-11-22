import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../enums/http_error_code.dart';

/// Pluggable parser that maps cross-cutting backend business error codes
/// into [GeneralNetworkError] (e.g., clock skew, HMAC failure).
abstract interface class GeneralBusinessErrorParser {
  GeneralNetworkError? parse(ErrorResponse errorResponse);
}

@LazySingleton(as: GeneralBusinessErrorParser)
class DefaultGeneralBusinessErrorParser implements GeneralBusinessErrorParser {
  const DefaultGeneralBusinessErrorParser();

  @override
  GeneralNetworkError? parse(ErrorResponse errorResponse) => null;
}

/// Pluggable parser for mapping Dio responses/exceptions into [RestResult].
abstract interface class ResponseParser {
  RestResult<T> parseSuccess<T>({
    required int? statusCode,
    required T? data,
    String? message,
  });

  RestResultFailure<T> parseFailure<T>(Object error, [StackTrace? stackTrace]);

  RestErrorResultFailure<T, E> parseTypedFailure<T, E>(
    Object error, {
    E? Function(Map<String, dynamic> json)? errorBodyParser,
    StackTrace? stackTrace,
  });
}

@LazySingleton(as: ResponseParser)
class DefaultResponseParser implements ResponseParser {
  const DefaultResponseParser(this._generalBusinessErrorParser);

  final GeneralBusinessErrorParser _generalBusinessErrorParser;

  @override
  RestResult<T> parseSuccess<T>({
    required int? statusCode,
    required T? data,
    String? message,
  }) =>
      RestResultSuccess<T>(
        code: statusCode,
        value: data,
        message: message,
      );

  @override
  RestResultFailure<T> parseFailure<T>(Object error, [StackTrace? stackTrace]) {
    if (error is DioException) {
      return _parseDioException<T>(error);
    }
    if (error is FormatException) {
      return RestResultFailure<T>(
        errorType: const OtherNetworkError(
          OtherNetworkErrorType.illegalJsonBodyError,
        ),
        errorReason: error.message,
        exception: error,
      );
    }
    final exception = error is Exception ? error : NetworkException('$error');
    return RestResultFailure<T>(
      errorType: const OtherNetworkError(OtherNetworkErrorType.otherError),
      errorReason: error.toString(),
      exception: exception,
    );
  }

  @override
  RestErrorResultFailure<T, E> parseTypedFailure<T, E>(
    Object error, {
    E? Function(Map<String, dynamic> json)? errorBodyParser,
    StackTrace? stackTrace,
  }) {
    final base = parseFailure<T>(error, stackTrace);
    E? typedError;
    final rawBody = base.errorBody?.rawBody;
    if (rawBody != null && errorBodyParser != null) {
      try {
        typedError = errorBodyParser(rawBody);
      } catch (_) {
        typedError = null;
      }
    }
    return RestErrorResultFailure<T, E>(
      code: base.code,
      errorBody: typedError,
      errorType: base.errorType,
      localizedErrorMessage: base.localizedErrorMessage,
      errorReason: base.errorReason,
      exception: base.exception,
    );
  }

  RestResultFailure<T> _parseDioException<T>(DioException e) {
    if (e.error is NetworkException) {
      final netEx = e.error! as NetworkException;
      if (netEx.statusCode == 0) {
        return RestResultFailure<T>(
          code: 0,
          errorType: const NetworkConnectionError(
            NetworkConnectionErrorType.noInternetConnection,
          ),
          errorReason: netEx.message,
          exception: netEx,
        );
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return RestResultFailure<T>(
          code: e.response?.statusCode,
          errorType: const NetworkConnectionError(
            NetworkConnectionErrorType.gatewayTimeout,
          ),
          errorReason: e.message ?? 'Connection timed out',
          exception: e,
        );
      case DioExceptionType.connectionError:
        return RestResultFailure<T>(
          code: e.response?.statusCode,
          errorType: const NetworkConnectionError(
            NetworkConnectionErrorType.noInternetConnection,
          ),
          errorReason: e.message ?? 'No internet connection',
          exception: e,
        );
      case DioExceptionType.cancel:
        return RestResultFailure<T>(
          code: e.response?.statusCode,
          errorType: const OtherNetworkError(OtherNetworkErrorType.cancelled),
          errorReason: e.message ?? 'Request cancelled',
          exception: e,
        );
      case DioExceptionType.badCertificate:
        return RestResultFailure<T>(
          code: e.response?.statusCode,
          errorType: const GeneralNetworkError(
            GeneralNetworkErrorType.sslPinningFailure,
          ),
          errorReason: e.message ?? 'SSL certificate verification failed',
          exception: e,
        );
      case DioExceptionType.badResponse:
        return _parseBadResponse<T>(e);
      case DioExceptionType.unknown:
        return RestResultFailure<T>(
          code: e.response?.statusCode,
          errorType: const OtherNetworkError(OtherNetworkErrorType.otherError),
          errorReason: e.message ?? 'Unexpected network error',
          exception: e,
        );
    }
  }

  RestResultFailure<T> _parseBadResponse<T>(DioException e) {
    final statusCode = e.response?.statusCode;
    final rawData = e.response?.data;
    ErrorResponse? errorResponse;

    if (rawData is Map<String, dynamic>) {
      errorResponse = ErrorResponse.fromJson(rawData);
    } else if (rawData is Map) {
      errorResponse = ErrorResponse.fromJson(
        rawData.map((k, v) => MapEntry(k.toString(), v)),
      );
    }

    if (errorResponse != null) {
      final generalError = _generalBusinessErrorParser.parse(errorResponse);
      if (generalError != null) {
        return RestResultFailure<T>(
          code: statusCode,
          errorBody: errorResponse,
          errorType: generalError,
          localizedErrorMessage: errorResponse.displayMessage,
          errorReason: errorResponse.displayMessage ?? 'General network error',
          exception: e,
        );
      }
    }

    final networkError = _mapStatusCode(statusCode, errorResponse);
    return RestResultFailure<T>(
      code: statusCode,
      errorBody: errorResponse,
      errorType: networkError,
      localizedErrorMessage: errorResponse?.displayMessage,
      errorReason: errorResponse?.displayMessage ??
          e.message ??
          'HTTP error $statusCode',
      exception: e,
    );
  }

  NetworkError _mapStatusCode(int? statusCode, ErrorResponse? errorResponse) {
    switch (statusCode) {
      case HttpErrorCode.unauthorized:
        return const NetworkConnectionError(
          NetworkConnectionErrorType.unauthorized,
        );
      case HttpErrorCode.forbidden:
        return const NetworkConnectionError(
          NetworkConnectionErrorType.forbidden,
        );
      case HttpErrorCode.notFound:
        return const NetworkConnectionError(
          NetworkConnectionErrorType.notFound,
        );
      case HttpErrorCode.requestTimeout:
      case HttpErrorCode.gatewayTimeout:
        return const NetworkConnectionError(
          NetworkConnectionErrorType.gatewayTimeout,
        );
      case HttpErrorCode.tooManyRequests:
        return const NetworkConnectionError(
          NetworkConnectionErrorType.tooManyRequests,
        );
      case HttpErrorCode.badGateway:
        return const NetworkConnectionError(
          NetworkConnectionErrorType.badGateway,
        );
      case HttpErrorCode.serviceUnavailable:
        return const NetworkConnectionError(
          NetworkConnectionErrorType.serviceUnavailable,
        );
      default:
        if (errorResponse != null) {
          return BusinessNetworkError(
            code: errorResponse.errorCode ?? errorResponse.code?.toString(),
            message: errorResponse.displayMessage,
          );
        }
        return const OtherNetworkError(OtherNetworkErrorType.otherError);
    }
  }
}
