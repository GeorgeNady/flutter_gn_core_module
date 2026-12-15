import '../models/rest_result.dart';

/// Translates HTTP responses and exceptions into structured [RestResult] instances.
abstract interface class ResponseParser {
  RestResult<T> parseSuccess<T>({
    required int statusCode,
    required T data,
    Map<String, List<String>> headers = const <String, List<String>>{},
  });

  RestResultFailure<T> parseFailure<T>(
    Object error, [
    StackTrace? stackTrace,
  ]);
}
