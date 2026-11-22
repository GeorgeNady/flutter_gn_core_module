/// Exception representing a failed network or API operation.
class NetworkException implements Exception {
  const NetworkException(
    this.message, {
    this.statusCode,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final int? statusCode;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() =>
      'NetworkException(statusCode: $statusCode, message: $message'
      '${cause != null ? ', cause: $cause' : ''})';
}
