import 'dart:math';
import 'dart:typed_data';

import 'package:core_utilities/core_utilities.dart';
import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';
import 'package:pointycastle/export.dart' as pc;

import 'isolate_runner.dart';

/// Generates cryptographically secure symmetric keys and nonces/IVs.
abstract interface class SecretKeyProvider {
  Uint8List generateSecretKey({int lengthBytes = 32});

  Uint8List generateIv({int lengthBytes = 12});
}

@LazySingleton(as: SecretKeyProvider)
class SecretKeyProviderImpl implements SecretKeyProvider {
  const SecretKeyProviderImpl(this._randomizationProvider);

  final RandomizationProvider _randomizationProvider;

  @override
  Uint8List generateSecretKey({int lengthBytes = 32}) =>
      _randomizationProvider.nextBytes(lengthBytes);

  @override
  Uint8List generateIv({int lengthBytes = 12}) =>
      _randomizationProvider.nextBytes(lengthBytes);
}

/// RSA key pair wrapper holding PointyCastle public and private keys.
class RsaKeyPair {
  const RsaKeyPair({
    required this.publicKey,
    required this.privateKey,
  });

  final pc.RSAPublicKey publicKey;
  final pc.RSAPrivateKey privateKey;
}

/// Generates RSA key pairs off the UI thread and performs RSA-OAEP-SHA256 operations.
abstract interface class KeyPairProvider {
  Future<RsaKeyPair> generateRsaKeyPair({int bitLength = 2048});

  Uint8List encryptRsaOaep({
    required Uint8List plainText,
    required pc.RSAPublicKey publicKey,
  });

  Uint8List decryptRsaOaep({
    required Uint8List cipherText,
    required pc.RSAPrivateKey privateKey,
  });
}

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
  return RsaKeyPair(
    publicKey: pair.publicKey as pc.RSAPublicKey,
    privateKey: pair.privateKey as pc.RSAPrivateKey,
  );
}

@LazySingleton(as: KeyPairProvider)
class KeyPairProviderImpl implements KeyPairProvider {
  const KeyPairProviderImpl();

  @override
  Future<RsaKeyPair> generateRsaKeyPair({int bitLength = 2048}) =>
      runCpuBound(() => _generateRsaKeyPairSync(bitLength));

  @override
  Uint8List encryptRsaOaep({
    required Uint8List plainText,
    required pc.RSAPublicKey publicKey,
  }) {
    final engine = pc.OAEPEncoding.withSHA256(pc.RSAEngine())
      ..init(true, pc.PublicKeyParameter<pc.RSAPublicKey>(publicKey));
    return _processInBlocks(engine, plainText);
  }

  @override
  Uint8List decryptRsaOaep({
    required Uint8List cipherText,
    required pc.RSAPrivateKey privateKey,
  }) {
    final engine = pc.OAEPEncoding.withSHA256(pc.RSAEngine())
      ..init(false, pc.PrivateKeyParameter<pc.RSAPrivateKey>(privateKey));
    return _processInBlocks(engine, cipherText);
  }

  Uint8List _processInBlocks(
    pc.AsymmetricBlockCipher engine,
    Uint8List input,
  ) {
    final numBlocks = (input.length / engine.inputBlockSize).ceil();
    final output = Uint8List(numBlocks * engine.outputBlockSize);
    var inputOffset = 0;
    var outputOffset = 0;

    while (inputOffset < input.length) {
      final chunkSize = (inputOffset + engine.inputBlockSize <= input.length)
          ? engine.inputBlockSize
          : input.length - inputOffset;
      outputOffset += engine.processBlock(
        input,
        inputOffset,
        chunkSize,
        output,
        outputOffset,
      );
      inputOffset += chunkSize;
    }

    return output.sublist(0, outputOffset);
  }
}

/// ECDH X25519 key agreement provider (pure Dart, constant-time, cross-platform).
abstract interface class KeyAgreementProvider {
  Future<crypto.SimpleKeyPair> generateKeyPair();

  Future<Uint8List> deriveSharedSecret({
    required crypto.SimpleKeyPair localKeyPair,
    required crypto.SimplePublicKey remotePublicKey,
  });
}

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
