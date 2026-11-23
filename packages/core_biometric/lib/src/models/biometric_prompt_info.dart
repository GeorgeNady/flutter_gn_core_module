import 'package:equatable/equatable.dart';

/// Configuration for the native platform biometric prompt.
class BiometricPromptInfo extends Equatable {
  const BiometricPromptInfo({
    required this.localizedReason,
    this.biometricOnly = true,
    this.stickyAuth = true,
    this.useErrorDialogs = true,
  });

  final String localizedReason;
  final bool biometricOnly;
  final bool stickyAuth;
  final bool useErrorDialogs;

  @override
  List<Object?> get props => [
        localizedReason,
        biometricOnly,
        stickyAuth,
        useErrorDialogs,
      ];
}
