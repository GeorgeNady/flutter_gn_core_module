part of 'network_error.dart';

final class NetworkConnectionError extends NetworkError {
  const NetworkConnectionError(this.type);

  final NetworkConnectionErrorType type;

  @override
  List<Object?> get props => [type];
}
