import 'package:core_biometric/core_biometric.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/error_codes.dart' as auth_error;
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _MockLocalAuth extends Mock implements LocalAuthentication {}

void main() {
  setUpAll(() {
    registerFallbackValue(const AuthenticationOptions());
  });

  group('BiometricProviderImpl', () {
    late _MockLocalAuth localAuth;
    late BiometricProviderImpl provider;

    setUp(() {
      localAuth = _MockLocalAuth();
      provider = BiometricProviderImpl(localAuth);
    });

    test('maps local_auth BiometricType to agnostic BiometricCapabilityType',
        () async {
      when(() => localAuth.getAvailableBiometrics()).thenAnswer(
        (_) async => <BiometricType>[
          BiometricType.face,
          BiometricType.fingerprint,
        ],
      );

      final result = await provider.getAvailableBiometrics();
      expect(
        result,
        [BiometricCapabilityType.face, BiometricCapabilityType.fingerprint],
      );
    });

    test('canAuthenticate allows device credentials when biometricOnly is false',
        () async {
      when(() => localAuth.isDeviceSupported()).thenAnswer((_) async => true);
      when(() => localAuth.canCheckBiometrics).thenAnswer((_) async => false);

      expect(await provider.canAuthenticate(biometricOnly: true), isFalse);
      expect(await provider.canAuthenticate(biometricOnly: false), isTrue);
    });

    test('distinguishes temporary vs permanent lockout', () async {
      when(
        () => localAuth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          authMessages: any(named: 'authMessages'),
          options: any(named: 'options'),
        ),
      ).thenThrow(PlatformException(code: auth_error.lockedOut));

      final tempResult = await provider.authenticate(
        const BiometricPromptInfo(localizedReason: 'Verify identity'),
      );
      expect(
        tempResult,
        const BiometricAuthFailure(
          AuthenticationErrorType.temporarilyLockedOut,
        ),
      );

      when(
        () => localAuth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          authMessages: any(named: 'authMessages'),
          options: any(named: 'options'),
        ),
      ).thenThrow(PlatformException(code: auth_error.permanentlyLockedOut));

      final permResult = await provider.authenticate(
        const BiometricPromptInfo(localizedReason: 'Verify identity'),
      );
      expect(
        permResult,
        const BiometricAuthFailure(
          AuthenticationErrorType.permanentlyLockedOut,
        ),
      );
    });

    test('handles MissingPluginException gracefully on unsupported platforms',
        () async {
      when(() => localAuth.isDeviceSupported())
          .thenThrow(MissingPluginException());
      when(() => localAuth.getAvailableBiometrics())
          .thenThrow(MissingPluginException());

      expect(await provider.isDeviceSupported(), isFalse);
      expect(await provider.getAvailableBiometrics(), isEmpty);
    });
  });
}
