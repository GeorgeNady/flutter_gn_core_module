import 'dart:typed_data';

import '../models/encrypted_payload.dart';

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
