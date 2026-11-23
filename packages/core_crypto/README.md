# `core_crypto` (Pure Dart)

Single-responsibility pure-Dart cryptography and signing engine (zero Flutter SDK coupling).

## Key Components
- `CryptoManager` — AES-256-GCM / AES-256-CBC text encryption, SHA-256/512, HMAC, and key lifecycle
- `SignatureProvider` (`HmacSha256SignatureProvider`) — Constant-time HMAC-SHA256 signing & verification
- `KeyPairProvider` — Non-blocking RSA-OAEP-SHA256 key generation via `Isolate.run` (with Web fallback)
- `KeyAgreementProvider` — Cross-platform ECDH X25519 shared secret derivation
- `SecretKeyProvider` — Cryptographically secure key & IV generation
- `JwsGenerator` & `JwtConfig` & `JwtHeader` — Compact HS256 JWS signing & verification
- `Encoder` — Base64, Base64Url, Hex encoding/decoding
- `KeystoreManager` — Pure key-storage interface implemented by your persistence/app layer

## DI Registration
Include `ExternalModule(CoreCryptoPackageModule)` in your app's `@InjectableInit`.
