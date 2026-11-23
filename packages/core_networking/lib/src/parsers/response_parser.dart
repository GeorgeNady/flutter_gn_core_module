import '../models/rest_error_result.dart';
import '../models/rest_result.dart';

/// Pluggable parser mapping Dio responses/exceptions into [RestResult] or [RestErrorResult].
abstract interface class ResponseParser {
  RestResult<T> parseSuccess<T>({
    required int? statusCode,
    required T? data,
    String? message,
  });

  RestResultFailure<T> parseFailure<T>(Object error, [StackTrace? stackTrace]);

  RestErrorResultFailure<T, E> parseTypedFailure<T, E>(
    Object error, {
    E? Function(Map<String, dynamic> json)? errorBodyParser,
    StackTrace? stackTrace,
  });
}
