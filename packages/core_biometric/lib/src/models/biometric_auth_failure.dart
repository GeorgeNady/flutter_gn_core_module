part of 'biometric_auth_result.dart';

final class BiometricAuthFailure extends BiometricAuthResult {
  const BiometricAuthFailure(this.errorType, {this.message});

  final AuthenticationErrorType errorType;
  final String? message;

  @override
  List<Object?> get props => [errorType, message];
}
