# Changelog

## [0.4.0] - 2026-12-29
### Added
- `EncryptedPayload.fromCombinedBytes` factory to parse `iv || cipherText || mac` binary payloads with length validation.

### Changed
- Generalized `runCpuBound` to accept `FutureOr<T>` computations and offloaded `AesGcmEncryptionProvider` encrypt/decrypt calls for payloads `>= 64 KB` onto a background isolate so large files never drop UI frames.

## [0.3.0] - 2026-12-15
### Changed
- Split source files to one public type per file and upgraded `get_it` to `^9.2.1`.

## [0.2.0] - 2026-11-23
### Changed
- Converted to **100% Pure Dart** (removed `flutter_secure_storage` direct coupling; `KeystoreManager` is a pure interface).
- Moved `KeyPairProvider.generateRsaKeyPair` off the UI thread using `Isolate.run` (with Web stub).
- Consolidated `SignatureProvider` (HMAC-SHA256) and `JwtConfig` into `core_crypto`.
- Removed gateway-specific `EncryptedTimestampGenerator`.

## [0.1.0] - 2026-11-22
### Added
- Initial release.
