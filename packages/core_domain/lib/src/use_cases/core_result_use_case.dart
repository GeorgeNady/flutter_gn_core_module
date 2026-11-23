import 'package:core_networking/core_networking.dart';
import 'package:meta/meta.dart';

import '../result/core_result.dart';
import '../result/error_mapper.dart';
import 'core_failure_dispatch_mixin.dart';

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
