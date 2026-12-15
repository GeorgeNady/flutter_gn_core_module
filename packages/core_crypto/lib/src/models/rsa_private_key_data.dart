import 'package:equatable/equatable.dart';

/// Library-agnostic RSA private key parameters.
class RsaPrivateKeyData extends Equatable {
  const RsaPrivateKeyData({
    required this.modulus,
    required this.privateExponent,
    this.p,
    this.q,
  });

  final BigInt modulus;
  final BigInt privateExponent;
  final BigInt? p;
  final BigInt? q;

  @override
  List<Object?> get props => [modulus, privateExponent, p, q];
}
