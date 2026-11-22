import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:injectable/injectable.dart';

/// Contract for generating and verifying request HMAC signatures.
abstract interface class SignatureProvider {
  String sign({
    required String payload,
    required String secret,
  });

  bool verify({
    required String payload,
    required String secret,
    required String signature,
  });
}

@LazySingleton(as: SignatureProvider)
class HmacSha256SignatureProvider implements SignatureProvider {
  const HmacSha256SignatureProvider();

  @override
  String sign({
    required String payload,
    required String secret,
  }) {
    final keyBytes = utf8.encode(secret);
    final payloadBytes = utf8.encode(payload);
    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(payloadBytes);
    return base64Encode(digest.bytes);
  }

  @override
  bool verify({
    required String payload,
    required String secret,
    required String signature,
  }) {
    final expected = sign(payload: payload, secret: secret);
    return _constantTimeEquals(expected, signature);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
