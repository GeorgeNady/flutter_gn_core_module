import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../models/network_error.dart';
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
    } on Object catch (error, stackTrace) {
      return _responseParser.parseFailure<T>(error, stackTrace);
    }
  }

  @override
  Future<RestResult<T>> callResponse<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      final response = await request();
      final data = response.data;
      if (data is! T) {
        return RestResultFailure<T>(
          error: SerializationNetworkError(
            message: 'Expected response body of type $T but received '
                '${data.runtimeType}.',
          ),
          statusCode: response.statusCode,
        );
      }
      return _responseParser.parseSuccess<T>(
        statusCode: response.statusCode ?? 200,
        data: data,
        headers: response.headers.map,
      );
    } on Object catch (error, stackTrace) {
      return _responseParser.parseFailure<T>(error, stackTrace);
    }
  }
}
