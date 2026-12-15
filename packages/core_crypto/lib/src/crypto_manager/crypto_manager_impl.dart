import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../models/encrypted_payload.dart';
import '../models/symmetric_algorithm.dart';
import '../providers/hashing_provider.dart';
import '../providers/symmetric_encryption_provider.dart';
import '../providers/symmetric_encryption_qualifiers.dart';
import '../utils/crypto_encoder.dart';
import 'crypto_manager.dart';

@LazySingleton(as: CryptoManager)
class CryptoManagerImpl implements CryptoManager {
  const CryptoManagerImpl(
    @Named(SymmetricEncryptionQualifiers.aesGcm) this._aesGcm,
    @Named(SymmetricEncryptionQualifiers.aesCbcHmac) this._aesCbc,
    this._hashingProvider,
  );

  final SymmetricEncryptionProvider _aesGcm;
  final SymmetricEncryptionProvider _aesCbc;
  final HashingProvider _hashingProvider;

  SymmetricEncryptionProvider _resolveSymmetric(SymmetricAlgorithm algorithm) =>
      switch (algorithm) {
        SymmetricAlgorithm.aesGcm256 => _aesGcm,
        SymmetricAlgorithm.aesCbcHmacSha256 => _aesCbc,
      };

  @override
  Future<EncryptedPayload> encryptText({
    required String plainText,
    required List<int> secretKey,
    SymmetricAlgorithm algorithm = SymmetricAlgorithm.aesGcm256,
    List<int> aad = const <int>[],
  }) =>
      _resolveSymmetric(algorithm).encrypt(
        plainText: utf8.encode(plainText),
        secretKey: secretKey,
        aad: aad,
      );

  @override
  Future<String> decryptText({
    required EncryptedPayload payload,
    required List<int> secretKey,
    SymmetricAlgorithm algorithm = SymmetricAlgorithm.aesGcm256,
    List<int> aad = const <int>[],
  }) async {
    final clearBytes = await _resolveSymmetric(algorithm).decrypt(
      payload: payload,
      secretKey: secretKey,
      aad: aad,
    );
    return utf8.decode(clearBytes);
  }

  @override
  Future<String> hashSha256Hex(String input) async {
    final digest = await _hashingProvider.sha256(utf8.encode(input));
    return CryptoEncoder.encodeHex(digest);
  }

  @override
  Future<String> hashSha512Hex(String input) async {
    final digest = await _hashingProvider.sha512(utf8.encode(input));
    return CryptoEncoder.encodeHex(digest);
  }
}
