import 'dart:typed_data';

extension CoreHexStringX on String {
  Uint8List hexToBytes() {
    final cleaned = replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length.isOdd) {
      throw const FormatException('Hex string must have an even length');
    }
    final bytes = Uint8List(cleaned.length ~/ 2);
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return bytes;
  }
}
