import 'package:core_networking/core_networking.dart';
import 'package:equatable/equatable.dart';

/// Unified domain-layer sealed result returned by repositories and use cases.
sealed class CoreResult<T> extends Equatable {
  const CoreResult();

  bool get isSuccess => this is CoreSuccess<T>;
  bool get isFailure => this is CoreFailure<T>;

  T? get dataOrNull => switch (this) {
        CoreSuccess<T>(:final data) => data,
        CoreFailure<T>() => null,
      };

  R fold<R>({
    required R Function(T? data) onSuccess,
    required R Function(CoreFailure<T> failure) onFailure,
  }) =>
      switch (this) {
        CoreSuccess<T>(:final data) => onSuccess(data),
        final CoreFailure<T> failure => onFailure(failure),
      };

  CoreResult<R> map<R>(R? Function(T? data) transform) => switch (this) {
        CoreSuccess<T>(:final data, :final code) => CoreSuccess<R>(
            data: transform(data),
            code: code,
          ),
        final CoreFailure<T> failure => failure.cast<R>(),
      };
}

final class CoreSuccess<T> extends CoreResult<T> {
  const CoreSuccess({this.data, this.code});

  final T? data;
  final int? code;

  @override
  List<Object?> get props => [data, code];
}

sealed class CoreFailure<T> extends CoreResult<T> {
  const CoreFailure({this.message});

  final String? message;

  CoreFailure<R> cast<R>() => switch (this) {
        CoreNetworkFailure<T>(:final message) =>
          CoreNetworkFailure<R>(message: message),
        CoreUnauthorizedFailure<T>(:final message) =>
          CoreUnauthorizedFailure<R>(message: message),
        CoreTimeoutFailure<T>(:final message) =>
          CoreTimeoutFailure<R>(message: message),
        CoreNoInternetFailure<T>(:final message) =>
          CoreNoInternetFailure<R>(message: message),
        CoreWafBlockedFailure<T>(:final message) =>
          CoreWafBlockedFailure<R>(message: message),
        CoreBusinessFailure<T>(:final code, :final message, :final errorData) =>
          CoreBusinessFailure<R>(
            code: code,
            message: message,
            errorData: errorData,
          ),
        CoreGeneralFailure<T>(:final type, :final message) =>
          CoreGeneralFailure<R>(type, message: message),
        CoreUnexpectedFailure<T>(:final message, :final cause) =>
          CoreUnexpectedFailure<R>(message: message, cause: cause),
      };

  @override
  List<Object?> get props => [message];
}

final class CoreNetworkFailure<T> extends CoreFailure<T> {
  const CoreNetworkFailure({super.message});
}

final class CoreUnauthorizedFailure<T> extends CoreFailure<T> {
  const CoreUnauthorizedFailure({super.message});
}

final class CoreTimeoutFailure<T> extends CoreFailure<T> {
  const CoreTimeoutFailure({super.message});
}

final class CoreNoInternetFailure<T> extends CoreFailure<T> {
  const CoreNoInternetFailure({super.message});
}

final class CoreWafBlockedFailure<T> extends CoreFailure<T> {
  const CoreWafBlockedFailure({super.message});
}

final class CoreBusinessFailure<T> extends CoreFailure<T> {
  const CoreBusinessFailure({
    this.code,
    super.message,
    this.errorData,
  });

  final String? code;
  final Object? errorData;

  @override
  List<Object?> get props => [code, message, errorData];
}

final class CoreGeneralFailure<T> extends CoreFailure<T> {
  const CoreGeneralFailure(this.type, {super.message});

  final GeneralNetworkErrorType type;

  @override
  List<Object?> get props => [type, message];
}

final class CoreUnexpectedFailure<T> extends CoreFailure<T> {
  const CoreUnexpectedFailure({super.message, this.cause});

  final Object? cause;

  @override
  List<Object?> get props => [message, cause];
}

/// Maps a [RestResultFailure] business error into a domain-specific [CoreFailure].
abstract interface class ErrorMapper {
  CoreFailure<T> mapError<T>(RestResultFailure<dynamic> failure);
}

/// Maps a typed [RestErrorResultFailure] into a domain-specific [CoreFailure].
abstract interface class ResultErrorMapper<E> {
  CoreFailure<T> mapError<T>(RestErrorResultFailure<dynamic, E> failure);
}
