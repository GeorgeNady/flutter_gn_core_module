import 'package:core_biometric/core_biometric.dart';
import 'package:core_crypto/core_crypto.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _MockBiometricProvider extends Mock implements BiometricProvider {}

class _FakeKeystore implements KeystoreManager {
  final Map<String, String> _map = <String, String>{};

  @override
  Future<bool> containsKey(String alias) async => _map.containsKey(alias);

  @override
  Future<void> deleteAll() async => _map.clear();

  @override
  Future<void> deleteKey(String alias) async => _map.remove(alias);

  @override
  Future<String?> getKey(String alias) async => _map[alias];

  @override
  Future<void> saveKey(String alias, String encodedKey) async =>
      _map[alias] = encodedKey;
}

void main() {
  setUpAll(() {
    registerFallbackValue(const BiometricPromptInfo(localizedReason: 'auth'));
  });

  group('BiometricCryptoProviderImpl', () {
    late _MockBiometricProvider biometricProvider;
    late _FakeKeystore keystore;
    late BiometricCryptoProviderImpl cryptoProvider;

    setUp(() {
      biometricProvider = _MockBiometricProvider();
      keystore = _FakeKeystore();
      const encoder = EncoderImpl();
      final cryptoManager = CryptoManagerImpl(
        AesGcmEncryptionProvider(),
        AesCbcEncryptionProvider(),
        HashingProviderImpl(),
        SecretKeyProviderImpl(RandomizationProviderImpl()),
        keystore,
        encoder,
      );
      cryptoProvider = BiometricCryptoProviderImpl(
        biometricProvider,
        cryptoManager,
        keystore,
        encoder,
      );
    });

    test('encrypts and decrypts when biometric succeeds', () async {
      when(() => biometricProvider.isDeviceSupported())
          .thenAnswer((_) async => true);
      when(() => biometricProvider.canCheckBiometrics())
          .thenAnswer((_) async => true);
      when(() => biometricProvider.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.strong]);
      when(() => biometricProvider.authenticate(any()))
          .thenAnswer((_) async => const BiometricAuthSuccess());

      const prompt = BiometricPromptInfo(localizedReason: 'Verify identity');
      final encrypted = await cryptoProvider.encryptWithBiometric(
        keyAlias: 'pin_key',
        plainText: 'my-secret-token',
        promptInfo: prompt,
      );

      final decrypted = await cryptoProvider.decryptWithBiometric(
        keyAlias: 'pin_key',
        encrypted: encrypted,
        promptInfo: prompt,
      );
      expect(decrypted, 'my-secret-token');
    });

    test('throws NotAuthenticatedException when user cancels', () async {
      when(() => biometricProvider.isDeviceSupported())
          .thenAnswer((_) async => true);
      when(() => biometricProvider.canCheckBiometrics())
          .thenAnswer((_) async => true);
      when(() => biometricProvider.getAvailableBiometrics())
          .thenAnswer((_) async => [BiometricType.fingerprint]);
      when(() => biometricProvider.authenticate(any())).thenAnswer(
        (_) async => const BiometricAuthFailure(
          AuthenticationErrorType.userCancelled,
        ),
      );

      await expectLater(
        () => cryptoProvider.encryptWithBiometric(
          keyAlias: 'pin_key',
          plainText: 'secret',
          promptInfo: const BiometricPromptInfo(localizedReason: 'Auth'),
        ),
        throwsA(isA<NotAuthenticatedException>()),
      );
    });
  });
}
