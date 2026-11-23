# `core_biometric`

Single-responsibility Flutter biometric authentication module with zero internal package dependencies.

## Key Components

| Component | Responsibility |
| --- | --- |
| `BiometricProvider` (`local_auth`) | Capability checks (`canAuthenticate`, `getAvailableBiometrics`) & user prompt returning sealed `BiometricAuthResult` |
| `BiometricPromptInfo` | Native dialog configuration (`localizedReason`, `biometricOnly`, `stickyAuth`) |
| `AuthenticationErrorType` | Normalized error categories across Android & iOS |
| `BiometricSessionHolder` | Ephemeral in-memory holder for an active biometric-verified session token |

> **Security Note:** Software-AES decryption gated only by `local_auth`'s boolean return value is not hardware-enforced like Android's `BiometricPrompt.CryptoObject`. Apps requiring OS/TEE biometric-bound secret keys should use native Keychain/Keystore biometric access control (e.g., `biometric_storage` or a dedicated platform channel).

## DI Registration

Include `ExternalModule(CoreBiometricPackageModule)` in your app's `@InjectableInit`.

## Usage Examples

### 1. Authenticating with Biometrics (`BiometricProvider`)
```dart
import 'package:core_biometric/core_biometric.dart';

Future<void> unlockWithBiometric(
  BiometricProvider biometric,
  BiometricSessionHolder sessionHolder,
) async {
  if (!await biometric.canAuthenticate()) {
    // Fallback to PIN / password login
    return;
  }

  final result = await biometric.authenticate(
    const BiometricPromptInfo(
      localizedReason: 'Verify your identity to continue',
      biometricOnly: true,
      stickyAuth: true,
    ),
  );

  switch (result) {
    case BiometricAuthSuccess():
      sessionHolder.setSessionData('verified-session-token');
    case BiometricAuthFailure(:final errorType):
      switch (errorType) {
        case AuthenticationErrorType.userCancelled:
          // User dismissed dialog — no error banner needed
          break;
        case AuthenticationErrorType.tooManyAttempts:
          // Show lockout message & offer password fallback
          break;
        case AuthenticationErrorType.noBiometricsEnrolled:
        case AuthenticationErrorType.notSecuredDevice:
        case AuthenticationErrorType.hardwareNotAvailable:
        case AuthenticationErrorType.biometricDisabled:
        case AuthenticationErrorType.unknown:
          // Fallback to standard login
          break;
      }
  }
}
```
