import 'package:meta/meta.dart';

/// Reactive stream use case emitting plain [Output] values (e.g., cache observation).
abstract class CoreFlowUseCase<Input, Output> {
  const CoreFlowUseCase();

  @protected
  Stream<Output> execute(Input input);

  Stream<Output> call(Input input) => execute(input);
}
