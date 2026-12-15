import 'jwt_config.dart';
import 'jwt_header.dart';

/// Generates and verifies compact JWS (HS256) tokens.
abstract interface class JwsGenerator {
  /// Generates an HS256-signed compact JWS.
  ///
  /// When [config] is provided, standard claims (`iss`, optional `aud`, `iat`,
  /// and `exp`) are populated unless already present in [payload].
  Future<String> generateHs256({
    required Map<String, dynamic> payload,
    required List<int> secretKey,
    JwtHeader header = const JwtHeader(),
    JwtConfig? config,
  });

  /// Verifies an HS256 compact JWS signature, header algorithm (`alg == 'HS256'`),
  /// and optionally validates `exp` and `nbf` claims against the current clock.
  Future<bool> verifyHs256({
    required String token,
    required List<int> secretKey,
    bool validateClaims = true,
    Duration clockSkew = Duration.zero,
  });
}
