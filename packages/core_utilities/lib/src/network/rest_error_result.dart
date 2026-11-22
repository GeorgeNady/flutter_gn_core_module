import 'package:equatable/equatable.dart';

import 'enums/network_error.dart';

/// Sealed result for API calls that return a strongly typed error body [E].
sealed class RestErrorResult<T, E> extends Equatable {
  const RestErrorResult();

  bool get isSuccess => this is RestErrorResultSuccess<T, E>;
  bool get isFailure => this is RestErrorResultFailure<T, E>;

  R fold<R>({
    required R Function(RestErrorResultSuccess<T, E> success) onSuccess,
    required R Function(RestErrorResultFailure<T, E> failure) onFailure,
  }) =>
      switch (this) {
        final RestErrorResultSuccess<T, E> s => onSuccess(s),
        final RestErrorResultFailure<T, E> f => onFailure(f),
      };
}

final class RestErrorResultSuccess<T, E> extends RestErrorResult<T, E> {
  const RestErrorResultSuccess({
    this.code,
    this.value,
  });

  final int? code;
  final T? value;

  @override
  List<Object?> get props => [code, value];
}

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
