part of 'network_error.dart';

final class GeneralNetworkError extends NetworkError {
  const GeneralNetworkError(this.type);

  final GeneralNetworkErrorType type;

  @override
  List<Object?> get props => [type];
}
