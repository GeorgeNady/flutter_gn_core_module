import 'package:equatable/equatable.dart';

/// Library-agnostic RSA public key parameters.
class RsaPublicKeyData extends Equatable {
  const RsaPublicKeyData({
    required this.modulus,
    required this.exponent,
  });

  final BigInt modulus;
  final BigInt exponent;

  @override
  List<Object?> get props => [modulus, exponent];
}
