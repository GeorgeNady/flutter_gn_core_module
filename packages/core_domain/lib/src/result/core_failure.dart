part of 'core_result.dart';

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
