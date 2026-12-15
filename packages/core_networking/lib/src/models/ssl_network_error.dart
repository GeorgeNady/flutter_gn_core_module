part of 'network_error.dart';

/// TLS handshake or certificate pinning validation failed.
final class SslNetworkError extends NetworkError {
  const SslNetworkError({super.message});

  @override
  List<Object?> get props => [message];
}
