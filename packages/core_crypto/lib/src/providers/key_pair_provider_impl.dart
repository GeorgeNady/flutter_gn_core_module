import 'dart:math';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:pointycastle/export.dart' as pc;

import '../models/rsa_key_pair.dart';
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
