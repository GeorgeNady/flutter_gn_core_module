import 'package:equatable/equatable.dart';

/// Platform-agnostic configuration for the native biometric prompt.
class BiometricPromptInfo extends Equatable {
  const BiometricPromptInfo({
    required this.localizedReason,
    this.biometricOnly = true,
    this.stickyAuth = true,
    this.useErrorDialogs = true,
    this.signInTitle,
    this.cancelButton,
    this.biometricHint,
    this.goToSettingsButton,
    this.goToSettingsDescription,
    this.lockOut,
  });

  final String localizedReason;
  final bool biometricOnly;
  final bool stickyAuth;
  final bool useErrorDialogs;

  /// Optional localized prompt labels (mapped internally to Android/iOS dialogs).
  final String? signInTitle;
  final String? cancelButton;
  final String? biometricHint;
  final String? goToSettingsButton;
  final String? goToSettingsDescription;
  final String? lockOut;

  @override
  List<Object?> get props => [
        localizedReason,
        biometricOnly,
        stickyAuth,
        useErrorDialogs,
        signInTitle,
        cancelButton,
        biometricHint,
        goToSettingsButton,
        goToSettingsDescription,
        lockOut,
      ];
}
