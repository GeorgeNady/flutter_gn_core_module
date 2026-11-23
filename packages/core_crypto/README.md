# `core_crypto` (Pure Dart)

Single-responsibility pure-Dart cryptography and signing engine (zero Flutter SDK coupling).

## Key Components

| Component | Responsibility |
| --- | --- |
| `CryptoManager` | AES-256-GCM / AES-256-CBC text encryption, SHA-256/512, HMAC, key lifecycle |
| `SignatureProvider` | Constant-time HMAC-SHA256 request signing & verification |
| `KeyPairProvider` | Non-blocking RSA-OAEP-SHA256 keypair generation via `Isolate.run` (Web-safe) |
| `KeyAgreementProvider` | Cross-platform ECDH X25519 shared secret derivation |
| `SecretKeyProvider` | Cryptographically secure key & IV generation |
| `JwsGenerator` & `JwtConfig` | Compact HS256 JWS token generation & verification |
| `Encoder` | Base64, Base64Url (unpadded), Hex encoding/decoding |
| `KeystoreManager` | Pure key-storage interface implemented by your persistence/app layer |

## DI Registration

Include `ExternalModule(CoreCryptoPackageModule)` in your app's `@InjectableInit`.

## Usage Examples

### 1. Symmetric Encryption (AES-256-GCM) & Key Management
```dart
import 'package:core_crypto/core_crypto.dart';

// Back KeystoreManager with core_persistence's secure CachingManager in your app
class SecureCacheKeystore implements KeystoreManager {
  SecureCacheKeystore(this._secureCache);
  final CachingManager _secureCache;

  @override
  Future<void> saveKey(String alias, String encodedKey) =>
      _secureCache.set(CacheKey('ks_$alias', encrypted: true), encodedKey);

  @override
  Future<String?> getKey(String alias) =>
      _secureCache.get(CacheKey('ks_$alias', encrypted: true));

  @override
  Future<bool> containsKey(String alias) =>
      _secureCache.containsKey(CacheKey('ks_$alias', encrypted: true));

  @override
  Future<void> deleteKey(String alias) =>
      _secureCache.remove(CacheKey('ks_$alias', encrypted: true));

  @override
  Future<void> deleteAll() => _secureCache.clear();
}

Future<void> encryptSensitiveData(
  CryptoManager crypto,
  KeystoreManager keystore,
) async {
  final key = await crypto.getOrCreateKey(
    alias: 'local_vault_key',
    keystore: keystore,
  );

  final encrypted = await crypto.encryptText(
    plainText: 'secret-payload',
    secretKey: key,
    algorithm: CryptoAlgorithm.aesGcm256,
  );

  final clearText = await crypto.decryptText(
    payload: encrypted,
    secretKey: key,
    algorithm: CryptoAlgorithm.aesGcm256,
  );
}
```

### 2. Request HMAC-SHA256 Signing (`SignatureProvider`)
```dart
final signer = sl<SignatureProvider>();

final signature = await signer.sign(
  payload: 'POST|/v1/orders|1700000000',
  secret: apiSigningSecret,
);

final isValid = await signer.verify(
  payload: 'POST|/v1/orders|1700000000',
  secret: apiSigningSecret,
  signature: signature,
);
```

### 3. Non-Blocking RSA-OAEP Encryption (`KeyPairProvider`)
```dart
import 'dart:convert';
import 'dart:typed_data';

final keyPairProvider = sl<KeyPairProvider>();

// Runs on a background isolate (Isolate.run) so the Flutter UI stays at 60/120fps
final pair = await keyPairProvider.generateRsaKeyPair(bitLength: 2048);

final cipherBytes = keyPairProvider.encryptRsaOaep(
  plainText: Uint8List.fromList(utf8.encode('symmetric-session-key')),
  publicKey: pair.publicKey,
);
final plainBytes = keyPairProvider.decryptRsaOaep(
  cipherText: cipherBytes,
  privateKey: pair.privateKey,
);
```

### 4. ECDH X25519 Key Agreement & JWS HS256
```dart
final ecdh = sl<KeyAgreementProvider>();
final localKeys = await ecdh.generateKeyPair();
final sharedSecret = await ecdh.deriveSharedSecret(
  localKeyPair: localKeys,
  remotePublicKey: serverPublicKey,
);

final jws = sl<JwsGenerator>();
final token = await jws.generateHs256(
  payload: {'sub': 'user-42', 'iat': 1700000000},
  secretKey: sharedSecret,
);
final verified = await jws.verifyHs256(token: token, secretKey: sharedSecret);
```
