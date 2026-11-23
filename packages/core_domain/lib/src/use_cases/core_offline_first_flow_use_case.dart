import 'package:core_networking/core_networking.dart';
import 'package:meta/meta.dart';

import '../result/core_result.dart';
import '../result/error_mapper.dart';
import 'core_failure_dispatch_mixin.dart';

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
