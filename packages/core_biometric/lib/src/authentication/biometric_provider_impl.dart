import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

import '../enums/authentication_error_type.dart';
import '../enums/biometric_capability_type.dart';
import '../models/biometric_auth_result.dart';
import '../models/biometric_prompt_info.dart';
import 'biometric_provider.dart';

@LazySingleton(as: BiometricProvider)
class BiometricProviderImpl implements BiometricProvider {
  const BiometricProviderImpl(this._localAuth);

  final LocalAuthentication _localAuth;

  @override
  Future<bool> isDeviceSupported() async {
    try {
      return await _localAuth.isDeviceSupported();
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> canAuthenticate({bool biometricOnly = true}) async {
    if (!await isDeviceSupported()) return false;
    if (!biometricOnly) return true;
    if (!await canCheckBiometrics()) return false;
    final available = await getAvailableBiometrics();
    return available.isNotEmpty;
  }

  @override
  Future<List<BiometricCapabilityType>> getAvailableBiometrics() async {
    try {
      final types = await _localAuth.getAvailableBiometrics();
      return types.map(_mapCapability).toList(growable: false);
    } on MissingPluginException {
      return const <BiometricCapabilityType>[];
    } on PlatformException {
      return const <BiometricCapabilityType>[];
    }
  }

  @override
  Future<BiometricAuthResult> authenticate(
    BiometricPromptInfo promptInfo,
  ) async {
    try {
      final authMessages = _buildAuthMessages(promptInfo);
      final authenticated = await _localAuth.authenticate(
        localizedReason: promptInfo.localizedReason,
        authMessages: authMessages,
        options: AuthenticationOptions(
          biometricOnly: promptInfo.biometricOnly,
          stickyAuth: promptInfo.stickyAuth,
          useErrorDialogs: promptInfo.useErrorDialogs,
        ),
      );
      return authenticated
          ? const BiometricAuthSuccess()
          : const BiometricAuthFailure(AuthenticationErrorType.userCancelled);
    } on MissingPluginException catch (e) {
      return BiometricAuthFailure(
        AuthenticationErrorType.hardwareNotAvailable,
        message: e.message,
      );
    } on PlatformException catch (e) {
      return BiometricAuthFailure(_mapErrorCode(e.code), message: e.message);
    } on Object catch (e) {
      return BiometricAuthFailure(
        AuthenticationErrorType.unknown,
        message: e.toString(),
      );
    }
  }

  @override
  Future<bool> stopAuthentication() async {
    try {
      return await _localAuth.stopAuthentication();
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Iterable<AuthMessages> _buildAuthMessages(BiometricPromptInfo info) =>
      <AuthMessages>[
        AndroidAuthMessages(
          signInTitle: info.signInTitle,
          cancelButton: info.cancelButton,
          biometricHint: info.biometricHint,
          goToSettingsButton: info.goToSettingsButton,
          goToSettingsDescription: info.goToSettingsDescription,
        ),
        IOSAuthMessages(
          cancelButton: info.cancelButton,
          goToSettingsButton: info.goToSettingsButton,
          goToSettingsDescription: info.goToSettingsDescription,
          lockOut: info.lockOut,
        ),
      ];

  BiometricCapabilityType _mapCapability(BiometricType type) => switch (type) {
        BiometricType.face => BiometricCapabilityType.face,
        BiometricType.fingerprint => BiometricCapabilityType.fingerprint,
        BiometricType.iris => BiometricCapabilityType.iris,
        BiometricType.strong => BiometricCapabilityType.strong,
        BiometricType.weak => BiometricCapabilityType.weak,
      };

  AuthenticationErrorType _mapErrorCode(String code) => switch (code) {
        auth_error.notAvailable => AuthenticationErrorType.hardwareNotAvailable,
        auth_error.notEnrolled => AuthenticationErrorType.noBiometricsEnrolled,
        auth_error.passcodeNotSet => AuthenticationErrorType.notSecuredDevice,
        auth_error.lockedOut => AuthenticationErrorType.temporarilyLockedOut,
        auth_error.permanentlyLockedOut =>
          AuthenticationErrorType.permanentlyLockedOut,
        auth_error.otherOperatingSystem =>
          AuthenticationErrorType.biometricDisabled,
        _ => AuthenticationErrorType.unknown,
      };
}
