import 'package:core_crypto/core_crypto.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../authentication/biometric_provider.dart';

/// Base exception hierarchy for biometric-guarded cryptographic operations.
sealed class BaseBiometricException implements Exception {
  const BaseBiometricException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NotSecuredDeviceException extends BaseBiometricException {
  const NotSecuredDeviceException([
    super.message = 'Device is not secured with a PIN, pattern, or passcode.',
  ]);
}

final class BiometricDisabledException extends BaseBiometricException {
  const BiometricDisabledException([
    super.message = 'Biometric authentication is disabled or unavailable.',
  ]);
}

final class BiometricChangedException extends BaseBiometricException {
  const BiometricChangedException([
    super.message = 'Biometric enrollment changed; key invalidated.',
  ]);
}

final class NotAuthenticatedException extends BaseBiometricException {
  const NotAuthenticatedException([
    super.message = 'Biometric authentication did not succeed.',
  ]);
}

/// Encrypted payload produced by [BiometricCryptoProvider].
class BiometricCryptoResult extends Equatable {
  const BiometricCryptoResult({
    required this.cipherTextBase64,
    required this.ivBase64,
    required this.macBase64,
  });

  final String cipherTextBase64;
  final String ivBase64;
  final String macBase64;

  @override
  List<Object?> get props => [cipherTextBase64, ivBase64, macBase64];
}

/// Contract for biometric-gated encryption and decryption backed by [KeystoreManager].
abstract interface class BiometricCryptoProvider {
  Future<bool> isDeviceSecure();

  Future<bool> canAuthenticate();

  Future<BiometricCryptoResult> encryptWithBiometric({
    required String keyAlias,
    required String plainText,
    required BiometricPromptInfo promptInfo,
    bool requireBiometricAuth = true,
  });

  Future<String> decryptWithBiometric({
    required String keyAlias,
    required BiometricCryptoResult encrypted,
    required BiometricPromptInfo promptInfo,
    bool requireBiometricAuth = true,
  });

  Future<void> deleteKey(String keyAlias);
}

@LazySingleton(as: BiometricCryptoProvider)
class BiometricCryptoProviderImpl implements BiometricCryptoProvider {
  const BiometricCryptoProviderImpl(
    this._biometricProvider,
    this._cryptoManager,
    this._keystoreManager,
    this._encoder,
  );

  final BiometricProvider _biometricProvider;
  final CryptoManager _cryptoManager;
  final KeystoreManager _keystoreManager;
  final Encoder _encoder;

  @override
  Future<bool> isDeviceSecure() => _biometricProvider.isDeviceSupported();

  @override
  Future<bool> canAuthenticate() async {
    final supported = await _biometricProvider.isDeviceSupported();
    if (!supported) return false;
    final canCheck = await _biometricProvider.canCheckBiometrics();
    if (!canCheck) return false;
    final available = await _biometricProvider.getAvailableBiometrics();
    return available.isNotEmpty;
  }

  @override
  Future<BiometricCryptoResult> encryptWithBiometric({
    required String keyAlias,
    required String plainText,
    required BiometricPromptInfo promptInfo,
    bool requireBiometricAuth = true,
  }) async {
    if (requireBiometricAuth) {
      await _requireAuthentication(promptInfo);
    }

    final key = await _cryptoManager.getOrCreateKey(keyAlias);
    final encrypted = await _cryptoManager.encryptText(
      plainText: plainText,
      secretKey: key,
    );

    return BiometricCryptoResult(
      cipherTextBase64: _encoder.encodeBase64(encrypted.cipherText),
      ivBase64: _encoder.encodeBase64(encrypted.iv),
      macBase64: _encoder.encodeBase64(encrypted.mac),
    );
  }

  @override
  Future<String> decryptWithBiometric({
    required String keyAlias,
    required BiometricCryptoResult encrypted,
    required BiometricPromptInfo promptInfo,
    bool requireBiometricAuth = true,
  }) async {
    if (requireBiometricAuth) {
      await _requireAuthentication(promptInfo);
    }

    final encodedKey = await _keystoreManager.getKey(keyAlias);
    if (encodedKey == null || encodedKey.isEmpty) {
      throw const BiometricChangedException(
        'Encryption key not found in keystore.',
      );
    }

    final key = _encoder.decodeBase64(encodedKey);
    final payload = EncryptedPayload(
      cipherText: _encoder.decodeBase64(encrypted.cipherTextBase64),
      iv: _encoder.decodeBase64(encrypted.ivBase64),
      mac: _encoder.decodeBase64(encrypted.macBase64),
    );
    return _cryptoManager.decryptText(payload: payload, secretKey: key);
  }

  @override
  Future<void> deleteKey(String keyAlias) =>
      _keystoreManager.deleteKey(keyAlias);

  Future<void> _requireAuthentication(BiometricPromptInfo promptInfo) async {
    if (!await isDeviceSecure()) {
      throw const NotSecuredDeviceException();
    }
    if (!await canAuthenticate()) {
      throw const BiometricDisabledException();
    }
    final result = await _biometricProvider.authenticate(promptInfo);
    switch (result) {
      case BiometricAuthSuccess():
        return;
      case BiometricAuthFailure(:final errorType, :final message):
        switch (errorType) {
          case AuthenticationErrorType.notSecuredDevice:
            throw NotSecuredDeviceException(message ?? 'Device is not secured.');
          case AuthenticationErrorType.biometricDisabled:
          case AuthenticationErrorType.hardwareNotAvailable:
          case AuthenticationErrorType.noBiometricsEnrolled:
            throw BiometricDisabledException(
              message ?? 'Biometric authentication is unavailable.',
            );
          case AuthenticationErrorType.userCancelled:
          case AuthenticationErrorType.tooManyAttempts:
          case AuthenticationErrorType.unknown:
            throw NotAuthenticatedException(
              message ?? 'Biometric authentication failed.',
            );
        }
    }
  }
}
