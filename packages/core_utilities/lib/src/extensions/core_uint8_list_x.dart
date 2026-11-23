import 'dart:typed_data';

extension CoreUint8ListX on Uint8List {
  String toHexString() {
    final buffer = StringBuffer();
    for (final byte in this) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
