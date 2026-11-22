import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

import '../parsers/response_parser.dart';

/// Executes Dio or Retrofit API calls and converts responses/exceptions into
/// [RestResult] or [RestErrorResult] via the injected [ResponseParser].
abstract interface class SafeApiCaller {
  Future<RestResult<T>> call<T>(Future<T> Function() request);

  Future<RestErrorResult<T, E>> callWithError<T, E>(
    Future<T> Function() request, {
    E? Function(Map<String, dynamic> json)? errorBodyParser,
  });
}

@LazySingleton(as: SafeApiCaller)
class SafeApiCallerImpl implements SafeApiCaller {
  const SafeApiCallerImpl(this._responseParser);

  final ResponseParser _responseParser;

  @override
  Future<RestResult<T>> call<T>(Future<T> Function() request) async {
    try {
      final data = await request();
      return _responseParser.parseSuccess<T>(statusCode: 200, data: data);
    } catch (error, stackTrace) {
      return _responseParser.parseFailure<T>(error, stackTrace);
    }
  }

  @override
  Future<RestErrorResult<T, E>> callWithError<T, E>(
    Future<T> Function() request, {
    E? Function(Map<String, dynamic> json)? errorBodyParser,
  }) async {
    try {
      final data = await request();
      return RestErrorResultSuccess<T, E>(code: 200, value: data);
    } catch (error, stackTrace) {
      return _responseParser.parseTypedFailure<T, E>(
        error,
        errorBodyParser: errorBodyParser,
        stackTrace: stackTrace,
      );
    }
  }
}
