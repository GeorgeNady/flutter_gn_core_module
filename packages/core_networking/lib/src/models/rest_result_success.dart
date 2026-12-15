part of 'rest_result.dart';

/// Successful HTTP response carrying [value], [code], and optional response [headers].
final class RestResultSuccess<T> extends RestResult<T> {
  const RestResultSuccess({
    required this.value,
    this.code = 200,
    this.headers = const <String, List<String>>{},
  });

  final int code;
  final T value;
  final Map<String, List<String>> headers;

  @override
  List<Object?> get props => [code, value, headers];
}
