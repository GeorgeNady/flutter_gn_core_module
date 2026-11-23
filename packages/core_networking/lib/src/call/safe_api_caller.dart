import '../models/rest_error_result.dart';
import '../models/rest_result.dart';

/// Executes Dio or Retrofit calls and maps results/exceptions into [RestResult] or [RestErrorResult].
abstract interface class SafeApiCaller {
  Future<RestResult<T>> call<T>(Future<T> Function() request);

  Future<RestErrorResult<T, E>> callWithError<T, E>(
    Future<T> Function() request, {
    E? Function(Map<String, dynamic> json)? errorBodyParser,
  });
}
