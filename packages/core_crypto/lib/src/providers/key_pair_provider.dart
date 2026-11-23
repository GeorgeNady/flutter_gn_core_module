import 'dart:typed_data';

import 'package:pointycastle/export.dart' as pc;

import '../models/rsa_key_pair.dart';

/// Generates RSA key pairs off the UI thread and performs RSA-OAEP-SHA256 operations.
abstract interface class KeyPairProvider {
  Future<RsaKeyPair> generateRsaKeyPair({int bitLength = 2048});

  Uint8List encryptRsaOaep({
    required Uint8List plainText,
    required pc.RSAPublicKey publicKey,
  });

  Uint8List decryptRsaOaep({
    required Uint8List cipherText,
    required pc.RSAPrivateKey privateKey,
  });
}
