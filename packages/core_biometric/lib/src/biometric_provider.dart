import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';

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

/// Sealed outcome of a biometric authentication attempt.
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

  Future<bool> canAuthenticate();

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

/// Ephemeral in-memory holder for an active biometric-authenticated session payload.
abstract interface class BiometricSessionHolder {
  void setSessionData(String value);

  String? getSessionData();

  bool get hasActiveSession;

  void clearSession();
}

@LazySingleton(as: BiometricSessionHolder)
class BiometricSessionHolderImpl implements BiometricSessionHolder {
  BiometricSessionHolderImpl();

  String? _sessionData;

  @override
  void setSessionData(String value) {
    _sessionData = value;
  }

  @override
  String? getSessionData() => _sessionData;

  @override
  bool get hasActiveSession =>
      _sessionData != null && _sessionData!.isNotEmpty;

  @override
  void clearSession() {
    _sessionData = null;
  }
}
