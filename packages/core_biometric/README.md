# `core_biometric`

Single-responsibility Flutter biometric authentication module with zero internal package dependencies.

## Key Components
- `BiometricProvider` (`local_auth`) — Capability checks (`isDeviceSupported`, `canCheckBiometrics`, `canAuthenticate`, `getAvailableBiometrics`) and user prompts returning sealed `BiometricAuthResult`
- `BiometricPromptInfo` & `AuthenticationErrorType` — Normalized prompt config & error mapping across Android and iOS
- `BiometricSessionHolder` — Ephemeral in-memory biometric session holder

> **Security Note:** Software-AES decryption gated only by `local_auth`'s boolean return value is not hardware-enforced like Android's `BiometricPrompt.CryptoObject`. Apps requiring OS/TEE biometric-bound secret keys should use native Keychain/Keystore biometric access control (e.g., `biometric_storage` or a dedicated platform channel).

## DI Registration
Include `ExternalModule(CoreBiometricPackageModule)` in your app's `@InjectableInit`.
