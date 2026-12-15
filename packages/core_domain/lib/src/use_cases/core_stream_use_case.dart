import '../result/core_result.dart';

/// Reactive stream domain use case accepting [Input] and emitting [CoreResult<Output>].
abstract interface class CoreStreamUseCase<Input, Output> {
  Stream<CoreResult<Output>> call(Input input);
}
