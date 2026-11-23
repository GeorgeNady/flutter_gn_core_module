import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;

/// ECDH X25519 key agreement provider (pure Dart, constant-time, cross-platform).
abstract interface class KeyAgreementProvider {
  Future<crypto.SimpleKeyPair> generateKeyPair();

  Future<Uint8List> deriveSharedSecret({
    required crypto.SimpleKeyPair localKeyPair,
    required crypto.SimplePublicKey remotePublicKey,
  });
}
