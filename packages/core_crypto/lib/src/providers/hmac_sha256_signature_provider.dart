import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../encoder/encoder.dart';
import 'hashing_provider.dart';
import 'signature_provider.dart';

@LazySingleton(as: SignatureProvider)
class HmacSha256SignatureProvider implements SignatureProvider {
  const HmacSha256SignatureProvider(this._hashingProvider, this._encoder);

  final HashingProvider _hashingProvider;
  final Encoder _encoder;

  @override
  Future<String> sign({
    required String payload,
    required String secret,
  }) async {
    final mac = await _hashingProvider.hmacSha256(
      data: utf8.encode(payload),
      secretKey: utf8.encode(secret),
    );
    return _encoder.encodeBase64(mac);
  }

  @override
  Future<bool> verify({
    required String payload,
    required String secret,
    required String signature,
  }) async {
    final expected = await sign(payload: payload, secret: secret);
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
