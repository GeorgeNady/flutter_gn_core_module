import '../result/core_result.dart';

/// Asynchronous domain use case requiring no input parameters.
abstract interface class CoreNoParamsUseCase<Output> {
  Future<CoreResult<Output>> call();
}
