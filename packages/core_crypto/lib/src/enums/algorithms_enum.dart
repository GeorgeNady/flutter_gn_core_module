import 'package:equatable/equatable.dart';

/// Supported cryptographic algorithm identifiers.
enum CryptoAlgorithm {
  aesGcm256,
  aesCbcPkcs7,
  rsaOaepSha256,
  sha256,
  sha512,
  hmacSha256,
  ecdhX25519,
}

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

/// Output of a symmetric encryption operation containing ciphertext, IV/nonce, and optional MAC.
class EncryptedPayload extends Equatable {
  const EncryptedPayload({
    required this.cipherText,
    required this.iv,
    this.mac = const <int>[],
  });

  final List<int> cipherText;
  final List<int> iv;
  final List<int> mac;

  /// Concatenates `iv + cipherText + mac` for compact transport.
  List<int> toCombinedBytes() => <int>[...iv, ...cipherText, ...mac];

  @override
  List<Object?> get props => [cipherText, iv, mac];
}
