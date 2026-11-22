# `core_crypto`

Pure-Dart cryptographic engine providing symmetric/asymmetric encryption, hashing, key agreement, JWS signing, and secure key storage.

## Key Components

| Component | Purpose |
| --- | --- |
| `CryptoManager` | High-level facade for AES-GCM/CBC text encryption, key lifecycle, SHA-256/512, and HMAC |
| `AesGcmEncryptionProvider` / `AesCbcEncryptionProvider` | Authenticated symmetric encryption (`cryptography`) |
| `KeyPairProvider` | RSA keypair generation and RSA-OAEP-SHA256 encryption/decryption (`pointycastle`) |
| `KeyAgreementProvider` | ECDH X25519 shared secret derivation |
| `SecretKeyProvider` | Cryptographically secure key & IV generation |
| `HashingProvider` | SHA-256, SHA-512, HMAC-SHA256 |
| `KeystoreManager` | Key-alias persistence backed by `flutter_secure_storage` |
| `JwsGenerator` | Compact HS256 JWS token signing & constant-time verification |
| `EncryptedTimestampGenerator` | AES-GCM encrypted UTC timestamp generator |
| `Encoder` | Base64, Base64Url (no padding), and Hex encoding/decoding |

## DI Registration

Include `ExternalModule(CoreCryptoPackageModule)` in your app's `@InjectableInit`.
