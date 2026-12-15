part of 'network_error.dart';

/// Response payload could not be parsed or decoded into the expected model.
final class SerializationNetworkError extends NetworkError {
  const SerializationNetworkError({
    super.message,
    this.cause,
  });

  final Object? cause;

  @override
  List<Object?> get props => [message, cause];
}
