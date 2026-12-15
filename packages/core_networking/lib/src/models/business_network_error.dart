part of 'network_error.dart';

/// Backend-defined business error carrying an application-specific [code].
final class BusinessNetworkError extends NetworkError {
  const BusinessNetworkError({
    required this.code,
    super.message,
    this.statusCode,
    this.fieldErrors = const <String, String>{},
    this.rawBody,
  });

  final String code;
  final int? statusCode;
  final Map<String, String> fieldErrors;
  final dynamic rawBody;

  @override
  List<Object?> get props => [code, message, statusCode, fieldErrors];
}
