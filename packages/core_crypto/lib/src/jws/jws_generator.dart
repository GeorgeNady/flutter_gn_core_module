import 'jwt_header.dart';

/// Generates and verifies compact JWS (HS256) tokens.
abstract interface class JwsGenerator {
  Future<String> generateHs256({
    required Map<String, dynamic> payload,
    required List<int> secretKey,
    JwtHeader header = const JwtHeader(),
  });

  Future<bool> verifyHs256({
    required String token,
    required List<int> secretKey,
  });
}
