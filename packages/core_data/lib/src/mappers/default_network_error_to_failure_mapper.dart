import 'package:core_domain/core_domain.dart';
import 'package:core_networking/core_networking.dart';
import 'package:injectable/injectable.dart';

import 'network_error_to_failure_mapper.dart';

/// Default HTTP-standard mapper from [NetworkError] to [CoreFailure].
@LazySingleton(as: NetworkErrorToFailureMapper)
class DefaultNetworkErrorToFailureMapper
    implements NetworkErrorToFailureMapper {
  const DefaultNetworkErrorToFailureMapper();

  @override
  CoreFailure map(NetworkError error, {int? statusCode}) => switch (error) {
        NoInternetNetworkError(:final message) =>
          NoInternetFailure(message: message),
        TimeoutNetworkError(:final message) => TimeoutFailure(message: message),
        CancelledNetworkError(:final message) =>
          CancelledFailure(message: message),
        SslNetworkError(:final message) =>
          NetworkFailure(message: message, code: 'SSL_ERROR'),
        ServerNetworkError(:final statusCode, :final message) =>
          ServerFailure(statusCode: statusCode, message: message),
        ClientNetworkError(
          statusCode: final clientCode,
          :final message,
          :final errorCode,
          :final fieldErrors,
        ) =>
          _mapClientError(
            statusCode: clientCode,
            message: message,
            errorCode: errorCode,
            fieldErrors: fieldErrors,
          ),
        BusinessNetworkError(
          :final code,
          :final message,
          statusCode: final bizStatus,
          :final fieldErrors,
        ) =>
          mapBusinessError(
            code: code,
            message: message,
            statusCode: bizStatus ?? statusCode,
            fieldErrors: fieldErrors,
          ),
        SerializationNetworkError(:final message, :final cause) =>
          UnexpectedFailure(
            message: message,
            code: 'SERIALIZATION_ERROR',
            cause: cause,
          ),
        UnknownNetworkError(:final message, :final cause) =>
          UnexpectedFailure(message: message, cause: cause),
      };

  /// Hook for subclasses to translate backend-specific business error codes
  /// into custom [CoreFailure] types without overriding standard HTTP handling.
  CoreFailure mapBusinessError({
    required String code,
    String? message,
    int? statusCode,
    Map<String, String> fieldErrors = const <String, String>{},
  }) {
    if (fieldErrors.isNotEmpty) {
      return ValidationFailure(
        message: message,
        code: code,
        fieldErrors: fieldErrors,
      );
    }
    if (statusCode == HttpErrorCode.unauthorized) {
      return UnauthorizedFailure(message: message, code: code);
    }
    if (statusCode == HttpErrorCode.forbidden) {
      return ForbiddenFailure(message: message, code: code);
    }
    if (statusCode == HttpErrorCode.notFound) {
      return NotFoundFailure(message: message, code: code);
    }
    return NetworkFailure(message: message, code: code);
  }

  CoreFailure _mapClientError({
    required int statusCode,
    String? message,
    String? errorCode,
    Map<String, String> fieldErrors = const <String, String>{},
  }) =>
      switch (statusCode) {
        HttpErrorCode.unauthorized =>
          UnauthorizedFailure(message: message, code: errorCode),
        HttpErrorCode.forbidden =>
          ForbiddenFailure(message: message, code: errorCode),
        HttpErrorCode.notFound =>
          NotFoundFailure(message: message, code: errorCode),
        HttpErrorCode.requestTimeout => TimeoutFailure(message: message),
        HttpErrorCode.unprocessableEntity ||
        HttpErrorCode.badRequest when fieldErrors.isNotEmpty =>
          ValidationFailure(
            message: message,
            code: errorCode,
            fieldErrors: fieldErrors,
          ),
        HttpErrorCode.unprocessableEntity =>
          ValidationFailure(message: message, code: errorCode),
        _ => NetworkFailure(
            message: message,
            code: errorCode ?? '$statusCode',
          ),
      };
}
