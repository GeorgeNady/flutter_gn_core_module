import 'package:core_networking/core_networking.dart';
import 'package:meta/meta.dart';

import '../result/core_result.dart';

/// Shared helper mixin dispatching [NetworkError] subtypes into [CoreFailure].
mixin CoreFailureDispatchMixin {
  @protected
  CoreFailure<T> dispatchNetworkError<T>({
    required NetworkError errorType,
    String? message,
    CoreFailure<T> Function()? onBusinessError,
  }) =>
      switch (errorType) {
        BusinessNetworkError(:final code, :final message) =>
          onBusinessError?.call() ??
              CoreBusinessFailure<T>(code: code, message: message),
        NetworkConnectionError(:final type) => switch (type) {
            NetworkConnectionErrorType.unauthorized =>
              CoreUnauthorizedFailure<T>(message: message),
            NetworkConnectionErrorType.gatewayTimeout =>
              CoreTimeoutFailure<T>(message: message),
            NetworkConnectionErrorType.noInternetConnection =>
              CoreNoInternetFailure<T>(message: message),
            NetworkConnectionErrorType.wafBlocked =>
              CoreWafBlockedFailure<T>(message: message),
            _ => CoreNetworkFailure<T>(message: message),
          },
        GeneralNetworkError(:final type) =>
          CoreGeneralFailure<T>(type, message: message),
        OtherNetworkError() => CoreNetworkFailure<T>(message: message),
      };
}
