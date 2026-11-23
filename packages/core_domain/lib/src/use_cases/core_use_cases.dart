import 'package:core_networking/core_networking.dart';
import 'package:meta/meta.dart';

import '../result/core_result.dart';

/// Sentinel input type for use cases that require no parameters.
final class NoParams {
  const NoParams();
}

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

/// Plain use case returning [Output] directly (no `RestResult` wrapping).
abstract class CoreUseCase<Input, Output> {
  const CoreUseCase();

  @protected
  Future<Output> execute(Input input);

  Future<Output> call(Input input) => execute(input);
}

/// Reactive stream use case emitting plain [Output] values (e.g., cache observation).
abstract class CoreFlowUseCase<Input, Output> {
  const CoreFlowUseCase();

  @protected
  Stream<Output> execute(Input input);

  Stream<Output> call(Input input) => execute(input);
}

/// Network use case mapping [RestResult] into domain-ready [CoreResult].
abstract class CoreResultUseCase<Input, Output> with CoreFailureDispatchMixin {
  const CoreResultUseCase({this.errorMapper});

  final ErrorMapper? errorMapper;

  @protected
  Future<CoreResult<Output>> execute(Input input);

  Future<CoreResult<Output>> call(Input input) => execute(input);

  @protected
  Future<CoreResult<Output>> handleSuccess(
    RestResultSuccess<Output> result,
  ) async =>
      CoreSuccess<Output>(data: result.value, code: result.code);

  @protected
  CoreFailure<Output> handleFailure(RestResultFailure<dynamic> result) =>
      dispatchNetworkError<Output>(
        errorType: result.errorType,
        message: result.localizedErrorMessage ?? result.errorReason,
        onBusinessError: errorMapper != null
            ? () => errorMapper!.mapError<Output>(result)
            : null,
      );
}

/// Network use case supporting strongly typed failure error bodies [ErrorBody].
abstract class CoreResultErrorUseCase<Input, Output, ErrorBody>
    with CoreFailureDispatchMixin {
  const CoreResultErrorUseCase({this.errorMapper});

  final ResultErrorMapper<ErrorBody>? errorMapper;

  @protected
  Future<CoreResult<Output>> execute(Input input);

  Future<CoreResult<Output>> call(Input input) => execute(input);

  @protected
  Future<CoreResult<Output>> handleSuccess(
    RestErrorResultSuccess<Output, ErrorBody> result,
  ) async =>
      CoreSuccess<Output>(data: result.value, code: result.code);

  @protected
  CoreFailure<Output> handleFailure(
    RestErrorResultFailure<dynamic, ErrorBody> result,
  ) =>
      dispatchNetworkError<Output>(
        errorType: result.errorType,
        message: result.localizedErrorMessage ?? result.errorReason,
        onBusinessError: errorMapper != null
            ? () => errorMapper!.mapError<Output>(result)
            : () => CoreBusinessFailure<Output>(
                  code: result.code?.toString(),
                  message: result.localizedErrorMessage ?? result.errorReason,
                  errorData: result.errorBody,
                ),
      );
}

/// Offline-first reactive stream use case mapping `Stream<RestResult<Output>>`
/// into `Stream<CoreResult<Output>>`.
abstract class CoreOfflineFirstFlowUseCase<Input, Output>
    with CoreFailureDispatchMixin {
  const CoreOfflineFirstFlowUseCase({this.errorMapper});

  final ErrorMapper? errorMapper;

  @protected
  Stream<CoreResult<Output>> execute(Input input);

  Stream<CoreResult<Output>> call(Input input) => execute(input);

  @protected
  CoreResult<Output> handleSuccess(RestResultSuccess<Output> result) =>
      CoreSuccess<Output>(data: result.value, code: result.code);

  @protected
  CoreFailure<Output> handleFailure(RestResultFailure<dynamic> result) =>
      dispatchNetworkError<Output>(
        errorType: result.errorType,
        message: result.localizedErrorMessage ?? result.errorReason,
        onBusinessError: errorMapper != null
            ? () => errorMapper!.mapError<Output>(result)
            : null,
      );
}
