import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';

import '../encoder/encoder.dart';
import '../models/crypto_models.dart';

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

/// Contract for generating and verifying request HMAC signatures (consolidated in `core_crypto`).
abstract interface class SignatureProvider {
  Future<String> sign({
    required String payload,
    required String secret,
  });

  Future<bool> verify({
    required String payload,
    required String secret,
    required String signature,
  });
}

@LazySingleton(as: SignatureProvider)
class HmacSha256SignatureProvider implements SignatureProvider {
  const HmacSha256SignatureProvider(this._hashingProvider, this._encoder);

  final HashingProvider _hashingProvider;
  final Encoder _encoder;

  @override
  Future<String> sign({
    required String payload,
    required String secret,
  }) async {
    final mac = await _hashingProvider.hmacSha256(
      data: utf8.encode(payload),
      secretKey: utf8.encode(secret),
    );
    return _encoder.encodeBase64(mac);
  }

  @override
  Future<bool> verify({
    required String payload,
    required String secret,
    required String signature,
  }) async {
    final expected = await sign(payload: payload, secret: secret);
    return _constantTimeEquals(expected, signature);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
