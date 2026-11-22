import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

/// Normalized biometric authentication error categories.
enum AuthenticationErrorType {
  userCancelled,
  tooManyAttempts,
  biometricDisabled,
  hardwareNotAvailable,
  noBiometricsEnrolled,
  notSecuredDevice,
  unknown,
}

/// Configuration for the platform biometric prompt dialog.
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

/// Outcome of a biometric authentication attempt.
sealed class BiometricAuthResult extends Equatable {
  const BiometricAuthResult();
}

final class BiometricAuthSuccess extends BiometricAuthResult {
  const BiometricAuthSuccess();

  @override
  List<Object?> get props => [];
}

final class BiometricAuthFailure extends BiometricAuthResult {
  const BiometricAuthFailure(this.errorType, {this.message});

  final AuthenticationErrorType errorType;
  final String? message;

  @override
  List<Object?> get props => [errorType, message];
}

/// Contract for checking device biometric capability and prompting the user.
abstract interface class BiometricProvider {
  Future<bool> isDeviceSupported();

  Future<bool> canCheckBiometrics();

  Future<List<BiometricType>> getAvailableBiometrics();

  Future<BiometricAuthResult> authenticate(BiometricPromptInfo promptInfo);

  Future<bool> stopAuthentication();
}

@LazySingleton(as: BiometricProvider)
class BiometricProviderImpl implements BiometricProvider {
  const BiometricProviderImpl(this._localAuth);

  final LocalAuthentication _localAuth;

  @override
  Future<bool> isDeviceSupported() => _localAuth.isDeviceSupported();

  @override
  Future<bool> canCheckBiometrics() => _localAuth.canCheckBiometrics;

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
      return BiometricAuthFailure(
        _mapErrorCode(e.code),
        message: e.message,
      );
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
