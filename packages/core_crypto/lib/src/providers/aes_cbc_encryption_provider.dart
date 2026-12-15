import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';

import '../models/encrypted_payload.dart';
import 'symmetric_encryption_provider.dart';
import 'symmetric_encryption_qualifiers.dart';

@Named(SymmetricEncryptionQualifiers.aesCbcHmac)
@LazySingleton(as: SymmetricEncryptionProvider)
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
    if (aad.isNotEmpty) {
      throw UnsupportedError(
        'AES-CBC-HMAC does not support AAD; use AES-GCM instead.',
      );
    }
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
    if (aad.isNotEmpty) {
      throw UnsupportedError(
        'AES-CBC-HMAC does not support AAD; use AES-GCM instead.',
      );
    }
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
