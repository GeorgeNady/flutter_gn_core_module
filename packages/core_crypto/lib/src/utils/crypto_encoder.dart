import 'dart:convert';
import 'dart:typed_data';

import 'package:convert/convert.dart';

/// Pure stateless encoding/decoding utilities for Base64, Base64Url, and Hex.
abstract final class CryptoEncoder {
  static String encodeBase64(List<int> bytes) => base64Encode(bytes);

  static Uint8List decodeBase64(String encoded) => base64Decode(encoded);

  static String encodeBase64Url(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');

  static Uint8List decodeBase64Url(String encoded) =>
      base64Url.decode(base64Url.normalize(encoded));

  static String encodeHex(List<int> bytes) => hex.encode(bytes);

  static Uint8List decodeHex(String input) {
    final cleaned = input.replaceAll(RegExp(r'\s+'), '');
    return Uint8List.fromList(hex.decode(cleaned));
  }
}
