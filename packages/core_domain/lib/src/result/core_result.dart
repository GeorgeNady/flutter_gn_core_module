import 'package:equatable/equatable.dart';

import '../failure/core_failure.dart';

part 'core_success.dart';
part 'core_error.dart';

/// Sealed domain-layer outcome holding either a non-null [CoreSuccess] value
/// of type [T] or a [CoreError] wrapping a [CoreFailure].
sealed class CoreResult<T> extends Equatable {
  const CoreResult();

  const factory CoreResult.success(T data) = CoreSuccess<T>;

  const factory CoreResult.error(CoreFailure failure) = CoreError<T>;

  bool get isSuccess => this is CoreSuccess<T>;

  bool get isError => this is CoreError<T>;

  bool get isFailure => isError;

  T? get dataOrNull => switch (this) {
        CoreSuccess<T>(:final data) => data,
        CoreError<T>() => null,
      };

  CoreFailure? get failureOrNull => switch (this) {
        CoreSuccess<T>() => null,
        CoreError<T>(:final failure) => failure,
      };

  T get dataOrThrow => switch (this) {
        CoreSuccess<T>(:final data) => data,
        CoreError<T>(:final failure) => throw failure,
      };

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(CoreFailure failure) onFailure,
  }) =>
      switch (this) {
        CoreSuccess<T>(:final data) => onSuccess(data),
        CoreError<T>(:final failure) => onFailure(failure),
      };

  CoreResult<R> map<R>(R Function(T data) transform) => switch (this) {
        CoreSuccess<T>(:final data) => CoreSuccess<R>(transform(data)),
        CoreError<T>(:final failure) => CoreError<R>(failure),
      };

  CoreResult<R> flatMap<R>(CoreResult<R> Function(T data) transform) =>
      switch (this) {
        CoreSuccess<T>(:final data) => transform(data),
        CoreError<T>(:final failure) => CoreError<R>(failure),
      };
}
