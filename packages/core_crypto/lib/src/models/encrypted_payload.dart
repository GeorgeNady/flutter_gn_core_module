import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Output of a symmetric encryption operation containing ciphertext, IV/nonce, and MAC.
class EncryptedPayload extends Equatable {
  const EncryptedPayload({
    required this.cipherText,
    required this.iv,
    this.mac = const <int>[],
  });

  /// Parses combined bytes laid out as `iv || cipherText || mac` (the inverse
  /// of [toCombinedBytes]).
  ///
  /// Throws a [FormatException] when [ivLength] or [macLength] is negative, or
  /// when [bytes] is shorter than `ivLength + macLength`.
  factory EncryptedPayload.fromCombinedBytes(
    List<int> bytes, {
    int ivLength = 12,
    int macLength = 16,
  }) {
    if (ivLength < 0 || macLength < 0) {
      throw const FormatException('IV and MAC lengths must be non-negative');
    }
    if (bytes.length < ivLength + macLength) {
      throw FormatException(
        'Encrypted payload too short: expected at least '
        '${ivLength + macLength} bytes, got ${bytes.length}',
      );
    }
    final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final cipherEnd = data.length - macLength;
    return EncryptedPayload(
      iv: Uint8List.sublistView(data, 0, ivLength),
      cipherText: Uint8List.sublistView(data, ivLength, cipherEnd),
      mac: Uint8List.sublistView(data, cipherEnd),
    );
  }

  final List<int> cipherText;
  final List<int> iv;
  final List<int> mac;

  List<int> toCombinedBytes() => <int>[...iv, ...cipherText, ...mac];

  @override
  List<Object?> get props => [cipherText, iv, mac];
}
