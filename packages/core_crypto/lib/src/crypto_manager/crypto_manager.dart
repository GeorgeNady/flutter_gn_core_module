import 'dart:typed_data';

import '../keystore/keystore_manager.dart';
import '../models/crypto_algorithm.dart';
import '../models/encrypted_payload.dart';

/// Pure-Dart cryptographic facade for symmetric encryption, key lifecycle, and hashing.
abstract interface class CryptoManager {
  Future<EncryptedPayload> encryptText({
    required String plainText,
    required List<int> secretKey,
    CryptoAlgorithm algorithm = CryptoAlgorithm.aesGcm256,
  });

  Future<String> decryptText({
    required EncryptedPayload payload,
    required List<int> secretKey,
    CryptoAlgorithm algorithm = CryptoAlgorithm.aesGcm256,
  });

  Future<Uint8List> getOrCreateKey({
    required String alias,
    required KeystoreManager keystore,
    int lengthBytes = 32,
  });

  Future<String> hashSha256Hex(String input);

  Future<String> hashSha512Hex(String input);

  Future<String> hmacSha256Base64({
    required String input,
    required List<int> secretKey,
  });
}
