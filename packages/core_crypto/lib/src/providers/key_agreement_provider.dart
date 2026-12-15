import 'dart:typed_data';

import '../models/key_agreement_key_pair.dart';

/// Library-agnostic ECDH X25519 key agreement provider.
abstract interface class KeyAgreementProvider {
  Future<KeyAgreementKeyPair> generateKeyPair();

  Future<Uint8List> deriveSharedSecret({
    required KeyAgreementKeyPair localKeyPair,
    required Uint8List remotePublicKeyBytes,
  });
}
