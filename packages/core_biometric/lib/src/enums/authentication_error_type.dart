/// Normalized biometric authentication error categories across platforms.
enum AuthenticationErrorType {
  userCancelled,
  temporarilyLockedOut,
  permanentlyLockedOut,
  biometricDisabled,
  hardwareNotAvailable,
  noBiometricsEnrolled,
  notSecuredDevice,
  unknown,
}
