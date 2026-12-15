part of 'network_error.dart';

/// Catch-all error when an unexpected failure occurs during a network call.
final class UnknownNetworkError extends NetworkError {
  const UnknownNetworkError({
    super.message,
    this.cause,
  });

  final Object? cause;

  @override
  List<Object?> get props => [message, cause];
}
