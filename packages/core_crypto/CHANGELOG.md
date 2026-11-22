# Changelog

All notable changes to `core_crypto` will be documented in this file.

## [0.1.0] - 2026-11-22

### Added
- `CryptoManager` facade with AES-256-GCM and AES-256-CBC+HMAC-SHA256 support.
- `KeyPairProvider` (RSA-OAEP-SHA256), `KeyAgreementProvider` (ECDH X25519), `SecretKeyProvider`.
- `HashingProvider`, `Encoder`, `KeystoreManager`, `JwsGenerator`, and `EncryptedTimestampGenerator`.
- `CoreCryptoPackageModule` injectable microPackage.
