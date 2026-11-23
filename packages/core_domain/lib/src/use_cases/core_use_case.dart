import 'package:meta/meta.dart';

/// Plain use case returning [Output] directly (no `RestResult` wrapping).
abstract class CoreUseCase<Input, Output> {
  const CoreUseCase();

  @protected
  Future<Output> execute(Input input);

  Future<Output> call(Input input) => execute(input);
}
