import 'dart:typed_data';

/// Cryptographic hashing & HMAC contract.
abstract interface class HashingProvider {
  Future<Uint8List> sha256(List<int> data);

  Future<Uint8List> sha512(List<int> data);

  Future<Uint8List> hmacSha256({
    required List<int> data,
    required List<int> secretKey,
  });
}
