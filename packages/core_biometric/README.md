# `core_biometric`

Biometric authentication and biometric-gated cryptography split into two clean layers (`authentication/` and `crypto/`).

## Key Components

| Component | Purpose |
| --- | --- |
| `BiometricProvider` | Platform biometric capability checks and user prompt (`local_auth`) returning sealed `BiometricAuthResult` |
| `BiometricPromptInfo` | Prompt configuration (`localizedReason`, `biometricOnly`, `stickyAuth`) |
| `AuthenticationErrorType` | Normalized error enum across Android & iOS |
| `BiometricCryptoProvider` | Biometric-gated AES-GCM encryption/decryption backed by `KeystoreManager` |
| `BaseBiometricException` | Sealed exceptions: `NotSecuredDeviceException`, `BiometricDisabledException`, `BiometricChangedException`, `NotAuthenticatedException` |

## DI Registration

Include `ExternalModule(CoreBiometricPackageModule)` (along with `CoreCryptoPackageModule` and `CoreUtilitiesPackageModule`) in your app's `@InjectableInit`.
