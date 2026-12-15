part of 'network_error.dart';

/// Connection, send, or receive timeout occurred.
final class TimeoutNetworkError extends NetworkError {
  const TimeoutNetworkError({super.message});

  @override
  List<Object?> get props => [message];
}
