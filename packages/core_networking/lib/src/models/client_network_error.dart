part of 'network_error.dart';

/// HTTP 4xx client error response (e.g. 400, 401, 403, 404, 409, 422, 429).
final class ClientNetworkError extends NetworkError {
  const ClientNetworkError({
    required this.statusCode,
    super.message,
    this.errorCode,
    this.fieldErrors = const <String, String>{},
    this.rawBody,
  });

  final int statusCode;
  final String? errorCode;
  final Map<String, String> fieldErrors;
  final dynamic rawBody;

  @override
  List<Object?> get props => [statusCode, message, errorCode, fieldErrors];
}
