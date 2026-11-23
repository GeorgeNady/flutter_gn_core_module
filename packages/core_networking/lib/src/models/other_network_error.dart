part of 'network_error.dart';

final class OtherNetworkError extends NetworkError {
  const OtherNetworkError(this.type);

  final OtherNetworkErrorType type;

  @override
  List<Object?> get props => [type];
}
