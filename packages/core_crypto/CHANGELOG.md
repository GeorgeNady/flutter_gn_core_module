# Changelog

## [0.2.0] - 2026-11-23
### Changed
- Converted to **100% Pure Dart** (removed `flutter_secure_storage` direct coupling; `KeystoreManager` is a pure interface).
- Moved `KeyPairProvider.generateRsaKeyPair` off the UI thread using `Isolate.run` (with Web stub).
- Consolidated `SignatureProvider` (HMAC-SHA256) and `JwtConfig` into `core_crypto`.
- Removed gateway-specific `EncryptedTimestampGenerator`.

## [0.1.0] - 2026-11-22
### Added
- Initial release.
