import 'dart:typed_data';

/// Encoding/decoding utilities for Base64, Base64Url (no padding), and Hex.
abstract interface class Encoder {
  String encodeBase64(List<int> bytes);

  Uint8List decodeBase64(String encoded);

  String encodeBase64Url(List<int> bytes);

  Uint8List decodeBase64Url(String encoded);

  String encodeHex(List<int> bytes);

  Uint8List decodeHex(String hex);
}
