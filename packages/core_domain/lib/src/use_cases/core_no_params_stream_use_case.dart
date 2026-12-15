import '../result/core_result.dart';

/// Reactive stream domain use case requiring no input parameters.
abstract interface class CoreNoParamsStreamUseCase<Output> {
  Stream<CoreResult<Output>> call();
}
