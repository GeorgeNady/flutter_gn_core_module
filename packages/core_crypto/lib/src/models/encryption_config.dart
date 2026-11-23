import 'package:equatable/equatable.dart';

import 'crypto_algorithm.dart';

/// Configuration for symmetric/asymmetric encryption parameters.
class EncryptionConfig extends Equatable {
  const EncryptionConfig({
    this.algorithm = CryptoAlgorithm.aesGcm256,
    this.keyLengthBytes = 32,
    this.nonceLengthBytes = 12,
    this.rsaBitLength = 2048,
  });

  final CryptoAlgorithm algorithm;
  final int keyLengthBytes;
  final int nonceLengthBytes;
  final int rsaBitLength;

  @override
  List<Object?> get props => [
        algorithm,
        keyLengthBytes,
        nonceLengthBytes,
        rsaBitLength,
      ];
}
