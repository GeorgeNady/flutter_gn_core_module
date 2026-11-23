part of 'rest_result.dart';

final class RestResultFailure<T> extends RestResult<T> {
  const RestResultFailure({
    this.code,
    this.errorBody,
    required this.errorType,
    this.localizedErrorMessage,
    required this.errorReason,
    required this.exception,
  });

  final int? code;
  final ErrorResponse? errorBody;
  final NetworkError errorType;
  final String? localizedErrorMessage;
  final String errorReason;
  final Exception exception;

  RestResultFailure<R> cast<R>() => RestResultFailure<R>(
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
