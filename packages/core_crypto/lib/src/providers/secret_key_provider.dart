import 'dart:typed_data';

/// Generates cryptographically secure symmetric keys and nonces/IVs.
abstract interface class SecretKeyProvider {
  Uint8List generateSecretKey({int lengthBytes = 32});

  Uint8List generateIv({int lengthBytes = 12});
}
