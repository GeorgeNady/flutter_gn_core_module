import 'package:core_utilities/core_utilities.dart';
import 'package:equatable/equatable.dart';

/// Presentation-layer sealed result returned by `CoreResultUseCase` and
/// `CoreOfflineFirstFlowUseCase`.
sealed class CoreResult<T> extends Equatable {
  const CoreResult();

  bool get isSuccess => this is CoreSuccess<T>;
  bool get isFailure => this is CoreFailure<T>;

  R fold<R>({
    required R Function(T? data) onSuccess,
    required R Function(CoreFailure<T> failure) onFailure,
  }) =>
      switch (this) {
        CoreSuccess<T>(:final data) => onSuccess(data),
        final CoreFailure<T> failure => onFailure(failure),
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

/// Maps a [RestResultFailure] with a business error into a domain-specific [CoreFailure].
abstract interface class ErrorMapper {
  CoreFailure<T> mapError<T>(RestResultFailure<dynamic> failure);
}

/// Maps a typed [RestErrorResultFailure] into a domain-specific [CoreFailure].
abstract interface class ResultErrorMapper<E> {
  CoreFailure<T> mapError<T>(RestErrorResultFailure<dynamic, E> failure);
}
