part of 'network_error.dart';

final class BusinessNetworkError extends NetworkError {
  const BusinessNetworkError({this.code, this.message});

  final String? code;
  final String? message;

  @override
  List<Object?> get props => [code, message];
}
