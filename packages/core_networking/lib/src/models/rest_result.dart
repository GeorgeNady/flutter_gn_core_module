import 'package:equatable/equatable.dart';

import 'error_response.dart';
import 'network_error.dart';

part 'rest_result_success.dart';
part 'rest_result_failure.dart';

/// Sealed transport-layer result returned by network calls.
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
