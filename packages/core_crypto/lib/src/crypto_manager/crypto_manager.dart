import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../encoder/encoder.dart';
import '../encryption_provider/encryption_provider.dart';
import '../enums/algorithms_enum.dart';
import '../key_providers/key_providers.dart';
import '../keystore_manager/keystore_manager.dart';

/// High-level facade orchestrating symmetric encryption, hashing, and keystore keys.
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

  Future<Uint8List> getOrCreateKey(String alias, {int lengthBytes = 32});

  Future<String> hashSha256Hex(String input);

  Future<String> hashSha512Hex(String input);

  Future<String> hmacSha256Base64({
    required String input,
    required List<int> secretKey,
  });
}

@LazySingleton(as: CryptoManager)
class CryptoManagerImpl implements CryptoManager {
  const CryptoManagerImpl(
    this._aesGcm,
    this._aesCbc,
    this._hashingProvider,
    this._secretKeyProvider,
    this._keystoreManager,
    this._encoder,
  );

  final AesGcmEncryptionProvider _aesGcm;
  final AesCbcEncryptionProvider _aesCbc;
  final HashingProvider _hashingProvider;
  final SecretKeyProvider _secretKeyProvider;
  final KeystoreManager _keystoreManager;
  final Encoder _encoder;

  SymmetricEncryptionProvider _resolveSymmetric(CryptoAlgorithm algorithm) =>
      switch (algorithm) {
        CryptoAlgorithm.aesGcm256 => _aesGcm,
        CryptoAlgorithm.aesCbcPkcs7 => _aesCbc,
        _ => throw ArgumentError.value(
            algorithm,
            'algorithm',
            'Only symmetric AES algorithms are supported here.',
          ),
      };

  @override
  Future<EncryptedPayload> encryptText({
    required String plainText,
    required List<int> secretKey,
    CryptoAlgorithm algorithm = CryptoAlgorithm.aesGcm256,
  }) =>
      _resolveSymmetric(algorithm).encrypt(
        plainText: utf8.encode(plainText),
        secretKey: secretKey,
      );

  @override
  Future<String> decryptText({
    required EncryptedPayload payload,
    required List<int> secretKey,
    CryptoAlgorithm algorithm = CryptoAlgorithm.aesGcm256,
  }) async {
    final clearBytes = await _resolveSymmetric(algorithm).decrypt(
      payload: payload,
      secretKey: secretKey,
    );
    return utf8.decode(clearBytes);
  }

  @override
  Future<Uint8List> getOrCreateKey(String alias, {int lengthBytes = 32}) async {
    final existing = await _keystoreManager.getKey(alias);
    if (existing != null && existing.isNotEmpty) {
      return _encoder.decodeBase64(existing);
    }
    final generated =
        _secretKeyProvider.generateSecretKey(lengthBytes: lengthBytes);
    await _keystoreManager.saveKey(alias, _encoder.encodeBase64(generated));
    return generated;
  }

  @override
  Future<String> hashSha256Hex(String input) async {
    final digest = await _hashingProvider.sha256(utf8.encode(input));
    return _encoder.encodeHex(digest);
  }

  @override
  Future<String> hashSha512Hex(String input) async {
    final digest = await _hashingProvider.sha512(utf8.encode(input));
    return _encoder.encodeHex(digest);
  }

  @override
  Future<String> hmacSha256Base64({
    required String input,
    required List<int> secretKey,
  }) async {
    final mac = await _hashingProvider.hmacSha256(
      data: utf8.encode(input),
      secretKey: secretKey,
    );
    return _encoder.encodeBase64(mac);
  }
}
