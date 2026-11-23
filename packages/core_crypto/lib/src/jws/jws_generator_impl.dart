import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../encoder/encoder.dart';
import '../providers/hashing_provider.dart';
import 'jws_generator.dart';
import 'jwt_header.dart';

@LazySingleton(as: JwsGenerator)
class JwsGeneratorImpl implements JwsGenerator {
  const JwsGeneratorImpl(this._encoder, this._hashingProvider);

  final Encoder _encoder;
  final HashingProvider _hashingProvider;

  @override
  Future<String> generateHs256({
    required Map<String, dynamic> payload,
    required List<int> secretKey,
    JwtHeader header = const JwtHeader(),
  }) async {
    final encodedHeader =
        _encoder.encodeBase64Url(utf8.encode(jsonEncode(header.toJson())));
    final encodedPayload =
        _encoder.encodeBase64Url(utf8.encode(jsonEncode(payload)));
    final signingInput = '$encodedHeader.$encodedPayload';
    final sigBytes = await _hashingProvider.hmacSha256(
      data: utf8.encode(signingInput),
      secretKey: secretKey,
    );
    final encodedSig = _encoder.encodeBase64Url(sigBytes);
    return '$signingInput.$encodedSig';
  }

  @override
  Future<bool> verifyHs256({
    required String token,
    required List<int> secretKey,
  }) async {
    final parts = token.split('.');
    if (parts.length != 3) return false;
    final signingInput = '${parts[0]}.${parts[1]}';
    final expectedBytes = await _hashingProvider.hmacSha256(
      data: utf8.encode(signingInput),
      secretKey: secretKey,
    );
    final expectedSig = _encoder.encodeBase64Url(expectedBytes);
    return _constantTimeEquals(expectedSig, parts[2]);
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
