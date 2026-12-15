part of 'network_error.dart';

/// Device is offline or host could not be reached.
final class NoInternetNetworkError extends NetworkError {
  const NoInternetNetworkError({super.message});

  @override
  List<Object?> get props => [message];
}
