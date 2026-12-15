import 'package:dio/dio.dart';

import '../models/rest_result.dart';

/// Executes network calls safely, wrapping exceptions into [RestResult].
abstract interface class SafeApiCaller {
  /// Executes an arbitrary async API call (e.g. a Retrofit method returning `T`).
  Future<RestResult<T>> call<T>(Future<T> Function() request);

  /// Executes a raw Dio [Response] call, preserving the real HTTP status code
  /// and response headers on [RestResultSuccess].
  Future<RestResult<T>> callResponse<T>(
    Future<Response<T>> Function() request,
  );
}
