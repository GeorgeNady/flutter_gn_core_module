import 'package:equatable/equatable.dart';

import 'enums/network_error.dart';
import 'models/error_response.dart';

/// Sealed result returned by network and repository calls.
sealed class RestResult<T> extends Equatable {
  const RestResult();

  bool get isSuccess => this is RestResultSuccess<T>;
  bool get isFailure => this is RestResultFailure<T>;

  R fold<R>({
    required R Function(RestResultSuccess<T> success) onSuccess,
    required R Function(RestResultFailure<T> failure) onFailure,
  }) =>
      switch (this) {
        final RestResultSuccess<T> s => onSuccess(s),
        final RestResultFailure<T> f => onFailure(f),
      };

  RestResult<R> map<R>(R? Function(T? value) transform) => switch (this) {
        final RestResultSuccess<T> s => RestResultSuccess<R>(
            code: s.code,
            value: transform(s.value),
            message: s.message,
          ),
        final RestResultFailure<T> f => f.cast<R>(),
      };
}

final class RestResultSuccess<T> extends RestResult<T> {
  const RestResultSuccess({
    this.code,
    this.value,
    this.message,
  });

  final int? code;
  final T? value;
  final String? message;

  @override
  List<Object?> get props => [code, value, message];
}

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

  /// Safely re-types a failure to another generic result type [R].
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
