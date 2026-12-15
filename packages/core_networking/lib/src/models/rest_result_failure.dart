part of 'rest_result.dart';

/// Failed network outcome carrying a structured [NetworkError].
final class RestResultFailure<T> extends RestResult<T> {
  const RestResultFailure({
    required this.error,
    this.statusCode,
    this.stackTrace,
  });

  final NetworkError error;
  final int? statusCode;
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => [error, statusCode];
}
