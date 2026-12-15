import 'package:equatable/equatable.dart';

import 'network_error.dart';

part 'rest_result_failure.dart';
part 'rest_result_success.dart';

/// Unified, exhaustive result wrapper for network calls.
sealed class RestResult<T> extends Equatable {
  const RestResult();

  bool get isSuccess => this is RestResultSuccess<T>;
  bool get isFailure => this is RestResultFailure<T>;

  T? get valueOrNull => switch (this) {
        RestResultSuccess<T>(:final value) => value,
        RestResultFailure<T>() => null,
      };

  NetworkError? get errorOrNull => switch (this) {
        RestResultSuccess<T>() => null,
        RestResultFailure<T>(:final error) => error,
      };

  R fold<R>({
    required R Function(RestResultSuccess<T> success) onSuccess,
    required R Function(RestResultFailure<T> failure) onFailure,
  }) =>
      switch (this) {
        final RestResultSuccess<T> s => onSuccess(s),
        final RestResultFailure<T> f => onFailure(f),
      };

  RestResult<R> map<R>(R Function(T value) transform) => switch (this) {
        RestResultSuccess<T>(
          :final code,
          :final value,
          :final headers,
        ) =>
          RestResultSuccess<R>(
            code: code,
            value: transform(value),
            headers: headers,
          ),
        RestResultFailure<T>(
          :final error,
          :final statusCode,
          :final stackTrace,
        ) =>
          RestResultFailure<R>(
            error: error,
            statusCode: statusCode,
            stackTrace: stackTrace,
          ),
      };
}
