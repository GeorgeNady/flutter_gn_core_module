import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';

import '../enums/algorithms_enum.dart';

/// Symmetric encryption contract (AES-GCM / AES-CBC).
abstract interface class SymmetricEncryptionProvider {
  Future<EncryptedPayload> encrypt({
    required List<int> plainText,
    required List<int> secretKey,
    List<int>? iv,
    List<int> aad = const <int>[],
  });

  Future<Uint8List> decrypt({
    required EncryptedPayload payload,
    required List<int> secretKey,
    List<int> aad = const <int>[],
  });
}

/// AES-256-GCM authenticated encryption provider.
@lazySingleton
class AesGcmEncryptionProvider implements SymmetricEncryptionProvider {
  AesGcmEncryptionProvider() : _algorithm = crypto.AesGcm.with256bits();

  final crypto.AesGcm _algorithm;

  @override
  Future<EncryptedPayload> encrypt({
    required List<int> plainText,
    required List<int> secretKey,
    List<int>? iv,
    List<int> aad = const <int>[],
  }) async {
    final key = crypto.SecretKey(secretKey);
    final nonce = iv ?? _algorithm.newNonce();
    final box = await _algorithm.encrypt(
      plainText,
      secretKey: key,
      nonce: nonce,
      aad: aad,
    );
    return EncryptedPayload(
      cipherText: box.cipherText,
      iv: box.nonce,
      mac: box.mac.bytes,
    );
  }

  @override
  Future<Uint8List> decrypt({
    required EncryptedPayload payload,
    required List<int> secretKey,
    List<int> aad = const <int>[],
  }) async {
    final key = crypto.SecretKey(secretKey);
    final box = crypto.SecretBox(
      payload.cipherText,
      nonce: payload.iv,
      mac: crypto.Mac(payload.mac),
    );
    final clear = await _algorithm.decrypt(box, secretKey: key, aad: aad);
    return Uint8List.fromList(clear);
  }
}

/// AES-256-CBC + HMAC-SHA256 provider.
@lazySingleton
class AesCbcEncryptionProvider implements SymmetricEncryptionProvider {
  AesCbcEncryptionProvider()
      : _algorithm = crypto.AesCbc.with256bits(
          macAlgorithm: crypto.Hmac.sha256(),
        );

  final crypto.AesCbc _algorithm;

  @override
  Future<EncryptedPayload> encrypt({
    required List<int> plainText,
    required List<int> secretKey,
    List<int>? iv,
    List<int> aad = const <int>[],
  }) async {
    final key = crypto.SecretKey(secretKey);
    final nonce = iv ?? _algorithm.newNonce();
    final box = await _algorithm.encrypt(
      plainText,
      secretKey: key,
      nonce: nonce,
    );
    return EncryptedPayload(
      cipherText: box.cipherText,
      iv: box.nonce,
      mac: box.mac.bytes,
    );
  }

  @override
  Future<Uint8List> decrypt({
    required EncryptedPayload payload,
    required List<int> secretKey,
    List<int> aad = const <int>[],
  }) async {
    final key = crypto.SecretKey(secretKey);
    final box = crypto.SecretBox(
      payload.cipherText,
      nonce: payload.iv,
      mac: crypto.Mac(payload.mac),
    );
    final clear = await _algorithm.decrypt(box, secretKey: key);
    return Uint8List.fromList(clear);
  }
}

/// Cryptographic hashing & HMAC contract.
abstract interface class HashingProvider {
  Future<Uint8List> sha256(List<int> data);

  Future<Uint8List> sha512(List<int> data);

  Future<Uint8List> hmacSha256({
    required List<int> data,
    required List<int> secretKey,
  });
}

@LazySingleton(as: HashingProvider)
class HashingProviderImpl implements HashingProvider {
  HashingProviderImpl();

  final _sha256 = crypto.Sha256();
  final _sha512 = crypto.Sha512();
  final _hmacSha256 = crypto.Hmac.sha256();

  @override
  Future<Uint8List> sha256(List<int> data) async {
    final hash = await _sha256.hash(data);
    return Uint8List.fromList(hash.bytes);
  }

  @override
  Future<Uint8List> sha512(List<int> data) async {
    final hash = await _sha512.hash(data);
    return Uint8List.fromList(hash.bytes);
  }

  @override
  Future<Uint8List> hmacSha256({
    required List<int> data,
    required List<int> secretKey,
  }) async {
    final mac = await _hmacSha256.calculateMac(
      data,
      secretKey: crypto.SecretKey(secretKey),
    );
    return Uint8List.fromList(mac.bytes);
  }
}
