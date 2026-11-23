/// Normalized biometric authentication error categories across Android & iOS.
enum AuthenticationErrorType {
  userCancelled,
  tooManyAttempts,
  biometricDisabled,
  hardwareNotAvailable,
  noBiometricsEnrolled,
  notSecuredDevice,
  unknown,
}
