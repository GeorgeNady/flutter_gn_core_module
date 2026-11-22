import 'dart:convert';
import 'dart:typed_data';

import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

/// Encoding/decoding utilities for Base64, Base64Url (no padding), and Hex.
abstract interface class Encoder {
  String encodeBase64(List<int> bytes);

  Uint8List decodeBase64(String encoded);

  String encodeBase64Url(List<int> bytes);

  Uint8List decodeBase64Url(String encoded);

  String encodeHex(List<int> bytes);

  Uint8List decodeHex(String hex);
}

@LazySingleton(as: Encoder)
class EncoderImpl implements Encoder {
  const EncoderImpl();

  @override
  String encodeBase64(List<int> bytes) => base64Encode(bytes);

  @override
  Uint8List decodeBase64(String encoded) => base64Decode(encoded);

  @override
  String encodeBase64Url(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');

  @override
  Uint8List decodeBase64Url(String encoded) =>
      base64Url.decode(base64Url.normalize(encoded));

  @override
  String encodeHex(List<int> bytes) => Uint8List.fromList(bytes).toHexString();

  @override
  Uint8List decodeHex(String hex) => hex.hexToBytes();
}
