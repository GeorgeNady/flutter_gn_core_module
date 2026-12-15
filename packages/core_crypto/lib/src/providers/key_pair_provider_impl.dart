import 'dart:math';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:pointycastle/export.dart' as pc;

import '../models/rsa_key_pair.dart';
import '../models/rsa_private_key_data.dart';
import '../models/rsa_public_key_data.dart';
import 'isolate_runner.dart';
import 'key_pair_provider.dart';

RsaKeyPair _generateRsaKeyPairSync(int bitLength) {
  final random = Random.secure();
  final seed = Uint8List.fromList(
    List<int>.generate(32, (_) => random.nextInt(256)),
  );
  final secureRandom = pc.FortunaRandom()..seed(pc.KeyParameter(seed));
  final keyGen = pc.RSAKeyGenerator()
    ..init(
      pc.ParametersWithRandom(
        pc.RSAKeyGeneratorParameters(BigInt.parse('65537'), bitLength, 64),
        secureRandom,
      ),
    );

  final pair = keyGen.generateKeyPair();
  final pub = pair.publicKey as pc.RSAPublicKey;
  final priv = pair.privateKey as pc.RSAPrivateKey;
  return RsaKeyPair(
    publicKey: RsaPublicKeyData(
      modulus: pub.modulus!,
      exponent: pub.exponent!,
    ),
    privateKey: RsaPrivateKeyData(
      modulus: priv.modulus!,
      privateExponent: priv.privateExponent!,
      p: priv.p,
      q: priv.q,
    ),
  );
}

Uint8List _encryptRsaOaepSync(Uint8List plainText, RsaPublicKeyData publicKey) {
  final pcPub = pc.RSAPublicKey(publicKey.modulus, publicKey.exponent);
  final engine = pc.OAEPEncoding.withSHA256(pc.RSAEngine())
    ..init(true, pc.PublicKeyParameter<pc.RSAPublicKey>(pcPub));

  if (plainText.length > engine.inputBlockSize) {
    throw ArgumentError.value(
      plainText.length,
      'plainText',
      'Payload exceeds RSA-OAEP single-block limit (${engine.inputBlockSize} bytes). '
      'Use hybrid AES-GCM + RSA key wrapping for larger payloads.',
    );
  }
  return engine.process(plainText);
}

Uint8List _decryptRsaOaepSync(
  Uint8List cipherText,
  RsaPrivateKeyData privateKey,
) {
  final pcPriv = pc.RSAPrivateKey(
    privateKey.modulus,
    privateKey.privateExponent,
    privateKey.p,
    privateKey.q,
  );
  final engine = pc.OAEPEncoding.withSHA256(pc.RSAEngine())
    ..init(false, pc.PrivateKeyParameter<pc.RSAPrivateKey>(pcPriv));

  if (cipherText.length > engine.inputBlockSize) {
    throw ArgumentError.value(
      cipherText.length,
      'cipherText',
      'Ciphertext exceeds RSA-OAEP block size (${engine.inputBlockSize} bytes).',
    );
  }
  return engine.process(cipherText);
}

@LazySingleton(as: KeyPairProvider)
class KeyPairProviderImpl implements KeyPairProvider {
  const KeyPairProviderImpl();

  @override
  Future<RsaKeyPair> generateRsaKeyPair({int bitLength = 2048}) =>
      runCpuBound(() => _generateRsaKeyPairSync(bitLength));

  @override
  Future<Uint8List> encryptRsaOaep({
    required Uint8List plainText,
    required RsaPublicKeyData publicKey,
  }) =>
      runCpuBound(() => _encryptRsaOaepSync(plainText, publicKey));

  @override
  Future<Uint8List> decryptRsaOaep({
    required Uint8List cipherText,
    required RsaPrivateKeyData privateKey,
  }) =>
      runCpuBound(() => _decryptRsaOaepSync(cipherText, privateKey));
}
