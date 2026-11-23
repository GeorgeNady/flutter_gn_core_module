import 'package:equatable/equatable.dart';

import 'network_error.dart';

part 'rest_error_result_success.dart';
part 'rest_error_result_failure.dart';

/// Sealed transport result for API calls returning a strongly typed error body [E].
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
