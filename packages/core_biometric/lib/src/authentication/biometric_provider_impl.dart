import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

import '../enums/authentication_error_type.dart';
import '../models/biometric_auth_result.dart';
import '../models/biometric_prompt_info.dart';
import 'biometric_provider.dart';

@LazySingleton(as: BiometricProvider)
class BiometricProviderImpl implements BiometricProvider {
  const BiometricProviderImpl(this._localAuth);

  final LocalAuthentication _localAuth;

  @override
  Future<bool> isDeviceSupported() => _localAuth.isDeviceSupported();

  @override
  Future<bool> canCheckBiometrics() => _localAuth.canCheckBiometrics;

  @override
  Future<bool> canAuthenticate() async {
    if (!await isDeviceSupported()) return false;
    if (!await canCheckBiometrics()) return false;
    final available = await getAvailableBiometrics();
    return available.isNotEmpty;
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() =>
      _localAuth.getAvailableBiometrics();

  @override
  Future<BiometricAuthResult> authenticate(
    BiometricPromptInfo promptInfo,
  ) async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: promptInfo.localizedReason,
        options: AuthenticationOptions(
          biometricOnly: promptInfo.biometricOnly,
          stickyAuth: promptInfo.stickyAuth,
          useErrorDialogs: promptInfo.useErrorDialogs,
        ),
      );
      return authenticated
          ? const BiometricAuthSuccess()
          : const BiometricAuthFailure(AuthenticationErrorType.userCancelled);
    } on PlatformException catch (e) {
      return BiometricAuthFailure(_mapErrorCode(e.code), message: e.message);
    } catch (e) {
      return BiometricAuthFailure(
        AuthenticationErrorType.unknown,
        message: e.toString(),
      );
    }
  }

  @override
  Future<bool> stopAuthentication() => _localAuth.stopAuthentication();

  AuthenticationErrorType _mapErrorCode(String code) {
    switch (code) {
      case auth_error.notAvailable:
        return AuthenticationErrorType.hardwareNotAvailable;
      case auth_error.notEnrolled:
        return AuthenticationErrorType.noBiometricsEnrolled;
      case auth_error.passcodeNotSet:
        return AuthenticationErrorType.notSecuredDevice;
      case auth_error.lockedOut:
      case auth_error.permanentlyLockedOut:
        return AuthenticationErrorType.tooManyAttempts;
      case auth_error.otherOperatingSystem:
        return AuthenticationErrorType.biometricDisabled;
      default:
        return AuthenticationErrorType.unknown;
    }
  }
}
