import 'package:equatable/equatable.dart';

/// Sealed hierarchy categorizing transport, server, business, and general errors.
sealed class NetworkError extends Equatable {
  const NetworkError();

  @override
  List<Object?> get props => [];
}

/// Transport-level / HTTP infrastructure failures.
enum NetworkConnectionErrorType {
  badGateway,
  unauthorized,
  forbidden,
  notFound,
  gatewayTimeout,
  noInternetConnection,
  wafBlocked,
  serviceUnavailable,
  tooManyRequests,
}

final class NetworkConnectionError extends NetworkError {
  const NetworkConnectionError(this.type);

  final NetworkConnectionErrorType type;

  @override
  List<Object?> get props => [type];
}

/// Domain/API business error returned by the backend with a status/business code.
final class BusinessNetworkError extends NetworkError {
  const BusinessNetworkError({this.code, this.message});

  final String? code;
  final String? message;

  @override
  List<Object?> get props => [code, message];
}

/// Cross-cutting security/protocol errors (clock skew, HMAC signature mismatch, etc.).
enum GeneralNetworkErrorType {
  wrongClockSettings,
  hmacSignatureFailure,
  sslPinningFailure,
}

final class GeneralNetworkError extends NetworkError {
  const GeneralNetworkError(this.type);

  final GeneralNetworkErrorType type;

  @override
  List<Object?> get props => [type];
}

/// Parsing / unexpected runtime errors.
enum OtherNetworkErrorType {
  illegalJsonBodyError,
  cancelled,
  otherError,
}

final class OtherNetworkError extends NetworkError {
  const OtherNetworkError(this.type);

  final OtherNetworkErrorType type;

  @override
  List<Object?> get props => [type];
}
