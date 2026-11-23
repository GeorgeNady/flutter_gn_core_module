import 'package:injectable/injectable.dart';

import '../models/rest_error_result.dart';
import '../models/rest_result.dart';
import '../parsers/response_parser.dart';
import 'safe_api_caller.dart';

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
