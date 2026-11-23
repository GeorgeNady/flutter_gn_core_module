import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';

import 'key_agreement_provider.dart';

@LazySingleton(as: KeyAgreementProvider)
class EcdhKeyAgreementProviderImpl implements KeyAgreementProvider {
  EcdhKeyAgreementProviderImpl() : _x25519 = crypto.X25519();

  final crypto.X25519 _x25519;

  @override
  Future<crypto.SimpleKeyPair> generateKeyPair() => _x25519.newKeyPair();

  @override
  Future<Uint8List> deriveSharedSecret({
    required crypto.SimpleKeyPair localKeyPair,
    required crypto.SimplePublicKey remotePublicKey,
  }) async {
    final secret = await _x25519.sharedSecretKey(
      keyPair: localKeyPair,
      remotePublicKey: remotePublicKey,
    );
    final bytes = await secret.extractBytes();
    return Uint8List.fromList(bytes);
  }
}
