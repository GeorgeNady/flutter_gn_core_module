import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';

import '../models/encrypted_payload.dart';
import 'isolate_runner.dart';
import 'symmetric_encryption_provider.dart';
import 'symmetric_encryption_qualifiers.dart';

@Named(SymmetricEncryptionQualifiers.aesGcm)
@LazySingleton(as: SymmetricEncryptionProvider)
class AesGcmEncryptionProvider implements SymmetricEncryptionProvider {
  AesGcmEncryptionProvider() : _algorithm = crypto.AesGcm.with256bits();

  /// Payloads at or above this byte size are offloaded to a background isolate
  /// so multi-megabyte file encryption/decryption never blocks UI frames.
  static const int _isolateThresholdBytes = 64 * 1024;

  final crypto.AesGcm _algorithm;

  @override
  Future<EncryptedPayload> encrypt({
    required List<int> plainText,
    required List<int> secretKey,
    List<int>? iv,
    List<int> aad = const <int>[],
  }) {
    if (plainText.length >= _isolateThresholdBytes) {
      final plainBytes = Uint8List.fromList(plainText);
      final keyBytes = Uint8List.fromList(secretKey);
      final ivBytes = iv == null ? null : Uint8List.fromList(iv);
      final aadBytes = aad.isEmpty ? const <int>[] : Uint8List.fromList(aad);
      return runCpuBound(
        () => _encryptWith(
          crypto.AesGcm.with256bits(),
          plainBytes,
          keyBytes,
          ivBytes,
          aadBytes,
        ),
      );
    }
    return _encryptWith(_algorithm, plainText, secretKey, iv, aad);
  }

  @override
  Future<Uint8List> decrypt({
    required EncryptedPayload payload,
    required List<int> secretKey,
    List<int> aad = const <int>[],
  }) {
    if (payload.cipherText.length >= _isolateThresholdBytes) {
      final cipherBytes = Uint8List.fromList(payload.cipherText);
      final ivBytes = Uint8List.fromList(payload.iv);
      final macBytes = Uint8List.fromList(payload.mac);
      final keyBytes = Uint8List.fromList(secretKey);
      final aadBytes = aad.isEmpty ? const <int>[] : Uint8List.fromList(aad);
      return runCpuBound(
        () => _decryptWith(
          crypto.AesGcm.with256bits(),
          cipherBytes,
          ivBytes,
          macBytes,
          keyBytes,
          aadBytes,
        ),
      );
    }
    return _decryptWith(
      _algorithm,
      payload.cipherText,
      payload.iv,
      payload.mac,
      secretKey,
      aad,
    );
  }

  static Future<EncryptedPayload> _encryptWith(
    crypto.AesGcm algorithm,
    List<int> plainText,
    List<int> secretKey,
    List<int>? iv,
    List<int> aad,
  ) async {
    final key = crypto.SecretKey(secretKey);
    final nonce = iv ?? algorithm.newNonce();
    final box = await algorithm.encrypt(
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

  static Future<Uint8List> _decryptWith(
    crypto.AesGcm algorithm,
    List<int> cipherText,
    List<int> iv,
    List<int> mac,
    List<int> secretKey,
    List<int> aad,
  ) async {
    final key = crypto.SecretKey(secretKey);
    final box = crypto.SecretBox(
      cipherText,
      nonce: iv,
      mac: crypto.Mac(mac),
    );
    final clear = await algorithm.decrypt(box, secretKey: key, aad: aad);
    return Uint8List.fromList(clear);
  }
}
