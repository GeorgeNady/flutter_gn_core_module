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

    test('returns BiometricAuthSuccess when platform authenticates', () async {
      when(
        () => localAuth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async => true);

      final result = await provider.authenticate(
        const BiometricPromptInfo(localizedReason: 'Unlock'),
      );
      expect(result, const BiometricAuthSuccess());
    });

    test('maps PlatformException error codes into AuthenticationErrorType',
        () async {
      when(
        () => localAuth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          options: any(named: 'options'),
        ),
      ).thenThrow(PlatformException(code: auth_error.lockedOut));

      final result = await provider.authenticate(
        const BiometricPromptInfo(localizedReason: 'Unlock'),
      );
      expect(
        result,
        const BiometricAuthFailure(AuthenticationErrorType.tooManyAttempts),
      );
    });
  });

  group('BiometricSessionHolderImpl', () {
    test('holds and clears ephemeral biometric session data', () {
      final holder = BiometricSessionHolderImpl();
      expect(holder.hasActiveSession, isFalse);

      holder.setSessionData('ephemeral-token');
      expect(holder.hasActiveSession, isTrue);
      expect(holder.getSessionData(), 'ephemeral-token');

      holder.clearSession();
      expect(holder.hasActiveSession, isFalse);
    });
  });
}
