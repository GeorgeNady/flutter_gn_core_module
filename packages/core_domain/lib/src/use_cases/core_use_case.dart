import '../result/core_result.dart';

/// Asynchronous domain use case accepting [Input] and returning [CoreResult<Output>].
abstract interface class CoreUseCase<Input, Output> {
  Future<CoreResult<Output>> call(Input input);
}
