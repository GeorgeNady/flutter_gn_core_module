part of 'rest_error_result.dart';

final class RestErrorResultFailure<T, E> extends RestErrorResult<T, E> {
  const RestErrorResultFailure({
    this.code,
    this.errorBody,
    required this.errorType,
    this.localizedErrorMessage,
    required this.errorReason,
    required this.exception,
  });

  final int? code;
  final E? errorBody;
  final NetworkError errorType;
  final String? localizedErrorMessage;
  final String errorReason;
  final Exception exception;

  RestErrorResultFailure<R, E> cast<R>() => RestErrorResultFailure<R, E>(
        code: code,
        errorBody: errorBody,
        errorType: errorType,
        localizedErrorMessage: localizedErrorMessage,
        errorReason: errorReason,
        exception: exception,
      );

  @override
  List<Object?> get props => [
        code,
        errorBody,
        errorType,
        localizedErrorMessage,
        errorReason,
        exception,
      ];
}
