part of 'network_error.dart';

/// HTTP 5xx server error response (e.g. 500, 502, 503, 504).
final class ServerNetworkError extends NetworkError {
  const ServerNetworkError({
    required this.statusCode,
    super.message,
    this.rawBody,
  });

  final int statusCode;
  final dynamic rawBody;

  @override
  List<Object?> get props => [statusCode, message];
}
