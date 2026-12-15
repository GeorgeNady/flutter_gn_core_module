import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';

import '../models/key_agreement_key_pair.dart';
import 'key_agreement_provider.dart';

@LazySingleton(as: KeyAgreementProvider)
class EcdhKeyAgreementProviderImpl implements KeyAgreementProvider {
  EcdhKeyAgreementProviderImpl() : _x25519 = crypto.X25519();

  final crypto.X25519 _x25519;

  @override
  Future<KeyAgreementKeyPair> generateKeyPair() async {
    final pair = await _x25519.newKeyPair();
    final publicKey = await pair.extractPublicKey();
    final privateBytes = await pair.extractPrivateKeyBytes();
    return KeyAgreementKeyPair(
      publicKeyBytes: Uint8List.fromList(publicKey.bytes),
      privateKeyBytes: Uint8List.fromList(privateBytes),
    );
  }

  @override
  Future<Uint8List> deriveSharedSecret({
    required KeyAgreementKeyPair localKeyPair,
    required Uint8List remotePublicKeyBytes,
  }) async {
    final localPair = crypto.SimpleKeyPairData(
      localKeyPair.privateKeyBytes,
      publicKey: crypto.SimplePublicKey(
        localKeyPair.publicKeyBytes,
        type: crypto.KeyPairType.x25519,
      ),
      type: crypto.KeyPairType.x25519,
    );
    final remotePublicKey = crypto.SimplePublicKey(
      remotePublicKeyBytes,
      type: crypto.KeyPairType.x25519,
    );
    final secret = await _x25519.sharedSecretKey(
      keyPair: localPair,
      remotePublicKey: remotePublicKey,
    );
    final bytes = await secret.extractBytes();
    return Uint8List.fromList(bytes);
  }
}
