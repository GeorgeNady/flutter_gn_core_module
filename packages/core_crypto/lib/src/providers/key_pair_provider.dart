import 'dart:typed_data';

import '../models/rsa_key_pair.dart';
import '../models/rsa_private_key_data.dart';
import '../models/rsa_public_key_data.dart';

/// Library-agnostic RSA key generation and async single-block RSA-OAEP-SHA256 contract.
abstract interface class KeyPairProvider {
  Future<RsaKeyPair> generateRsaKeyPair({int bitLength = 2048});

  Future<Uint8List> encryptRsaOaep({
    required Uint8List plainText,
    required RsaPublicKeyData publicKey,
  });

  Future<Uint8List> decryptRsaOaep({
    required Uint8List cipherText,
    required RsaPrivateKeyData privateKey,
  });
}
