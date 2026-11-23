import 'package:equatable/equatable.dart';

/// Output of a symmetric encryption operation containing ciphertext, IV/nonce, and MAC.
class EncryptedPayload extends Equatable {
  const EncryptedPayload({
    required this.cipherText,
    required this.iv,
    this.mac = const <int>[],
  });

  final List<int> cipherText;
  final List<int> iv;
  final List<int> mac;

  List<int> toCombinedBytes() => <int>[...iv, ...cipherText, ...mac];

  @override
  List<Object?> get props => [cipherText, iv, mac];
}
