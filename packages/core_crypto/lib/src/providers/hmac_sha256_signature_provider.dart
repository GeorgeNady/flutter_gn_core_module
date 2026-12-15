import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../utils/constant_time_equals.dart';
import '../utils/crypto_encoder.dart';
import 'hashing_provider.dart';
import 'signature_provider.dart';

@LazySingleton(as: SignatureProvider)
class HmacSha256SignatureProvider implements SignatureProvider {
  const HmacSha256SignatureProvider(this._hashingProvider);

  final HashingProvider _hashingProvider;

  @override
  Future<String> sign({
    required String payload,
    required String secret,
  }) async {
    final mac = await _hashingProvider.hmacSha256(
      data: utf8.encode(payload),
      secretKey: utf8.encode(secret),
    );
    return CryptoEncoder.encodeBase64(mac);
  }

  @override
  Future<bool> verify({
    required String payload,
    required String secret,
    required String signature,
  }) async {
    final expected = await sign(payload: payload, secret: secret);
    return ConstantTimeEquals.strings(expected, signature);
  }
}
