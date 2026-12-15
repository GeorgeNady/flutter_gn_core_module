import '../models/encrypted_payload.dart';
import '../models/symmetric_algorithm.dart';

/// Pure-Dart cryptographic facade for symmetric text encryption and hashing.
abstract interface class CryptoManager {
  Future<EncryptedPayload> encryptText({
    required String plainText,
    required List<int> secretKey,
    SymmetricAlgorithm algorithm = SymmetricAlgorithm.aesGcm256,
    List<int> aad = const <int>[],
  });

  Future<String> decryptText({
    required EncryptedPayload payload,
    required List<int> secretKey,
    SymmetricAlgorithm algorithm = SymmetricAlgorithm.aesGcm256,
    List<int> aad = const <int>[],
  });

  Future<String> hashSha256Hex(String input);

  Future<String> hashSha512Hex(String input);
}
