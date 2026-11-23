import 'package:equatable/equatable.dart';

/// Standard JWT configuration parameters.
class JwtConfig extends Equatable {
  const JwtConfig({
    required this.issuer,
    this.audience,
    this.expiration = const Duration(minutes: 15),
    this.algorithm = 'HS256',
  });

  final String issuer;
  final String? audience;
  final Duration expiration;
  final String algorithm;

  @override
  List<Object?> get props => [issuer, audience, expiration, algorithm];
}
