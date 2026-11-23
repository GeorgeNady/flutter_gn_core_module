import 'package:core_networking/core_networking.dart';
import 'package:meta/meta.dart';

import '../result/core_result.dart';
import '../result/result_error_mapper.dart';
import 'core_failure_dispatch_mixin.dart';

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
