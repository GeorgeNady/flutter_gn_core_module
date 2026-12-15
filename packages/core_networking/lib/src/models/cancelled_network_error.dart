part of 'network_error.dart';

/// Request was explicitly cancelled before completion.
final class CancelledNetworkError extends NetworkError {
  const CancelledNetworkError({super.message});

  @override
  List<Object?> get props => [message];
}
