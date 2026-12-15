import 'dart:convert';

import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

import '../providers/hashing_provider.dart';
import '../utils/constant_time_equals.dart';
import '../utils/crypto_encoder.dart';
import 'jws_generator.dart';
import 'jwt_config.dart';
import 'jwt_header.dart';

@LazySingleton(as: JwsGenerator)
class JwsGeneratorImpl implements JwsGenerator {
  const JwsGeneratorImpl(this._hashingProvider, this._clock);

  final HashingProvider _hashingProvider;
  final Clock _clock;

  static const String _hs256Alg = 'HS256';

  @override
  Future<String> generateHs256({
    required Map<String, dynamic> payload,
    required List<int> secretKey,
    JwtHeader header = const JwtHeader(),
    JwtConfig? config,
  }) async {
    if (header.alg != _hs256Alg) {
      throw ArgumentError.value(
        header.alg,
        'header.alg',
        'generateHs256 only supports $_hs256Alg.',
      );
    }

    final effectivePayload = Map<String, dynamic>.of(payload);
    if (config != null) {
      final nowSeconds = _clock.currentEpochMillis() ~/ 1000;
      effectivePayload.putIfAbsent('iss', () => config.issuer);
      if (config.audience != null) {
        effectivePayload.putIfAbsent('aud', () => config.audience);
      }
      effectivePayload.putIfAbsent('iat', () => nowSeconds);
      effectivePayload.putIfAbsent(
        'exp',
        () => nowSeconds + config.expiration.inSeconds,
      );
    }

    final encodedHeader = CryptoEncoder.encodeBase64Url(
      utf8.encode(jsonEncode(header.toJson())),
    );
    final encodedPayload = CryptoEncoder.encodeBase64Url(
      utf8.encode(jsonEncode(effectivePayload)),
    );
    final signingInput = '$encodedHeader.$encodedPayload';
    final sigBytes = await _hashingProvider.hmacSha256(
      data: utf8.encode(signingInput),
      secretKey: secretKey,
    );
    final encodedSig = CryptoEncoder.encodeBase64Url(sigBytes);
    return '$signingInput.$encodedSig';
  }

  @override
  Future<bool> verifyHs256({
    required String token,
    required List<int> secretKey,
    bool validateClaims = true,
    Duration clockSkew = Duration.zero,
  }) async {
    final parts = token.split('.');
    if (parts.length != 3) return false;

    final Map<String, dynamic> headerMap;
    try {
      final decodedHeader = jsonDecode(
        utf8.decode(CryptoEncoder.decodeBase64Url(parts[0])),
      );
      if (decodedHeader is! Map<String, dynamic>) return false;
      headerMap = decodedHeader;
    } on Object {
      return false;
    }

    if (headerMap['alg'] != _hs256Alg) return false;

    final signingInput = '${parts[0]}.${parts[1]}';
    final expectedBytes = await _hashingProvider.hmacSha256(
      data: utf8.encode(signingInput),
      secretKey: secretKey,
    );
    final expectedSig = CryptoEncoder.encodeBase64Url(expectedBytes);
    if (!ConstantTimeEquals.strings(expectedSig, parts[2])) {
      return false;
    }

    if (!validateClaims) return true;

    final Map<String, dynamic> payloadMap;
    try {
      final decodedPayload = jsonDecode(
        utf8.decode(CryptoEncoder.decodeBase64Url(parts[1])),
      );
      if (decodedPayload is! Map<String, dynamic>) return false;
      payloadMap = decodedPayload;
    } on Object {
      return false;
    }

    final nowSeconds = _clock.currentEpochMillis() ~/ 1000;
    final skewSeconds = clockSkew.inSeconds.abs();

    final exp = payloadMap['exp'];
    if (exp != null) {
      if (exp is! num) return false;
      if (nowSeconds - skewSeconds >= exp.toInt()) return false;
    }

    final nbf = payloadMap['nbf'];
    if (nbf != null) {
      if (nbf is! num) return false;
      if (nowSeconds + skewSeconds < nbf.toInt()) return false;
    }

    return true;
  }
}
