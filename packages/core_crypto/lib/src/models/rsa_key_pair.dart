import 'package:equatable/equatable.dart';

import 'rsa_private_key_data.dart';
import 'rsa_public_key_data.dart';

/// Library-agnostic RSA key pair value object.
class RsaKeyPair extends Equatable {
  const RsaKeyPair({
    required this.publicKey,
    required this.privateKey,
  });

  final RsaPublicKeyData publicKey;
  final RsaPrivateKeyData privateKey;

  @override
  List<Object?> get props => [publicKey, privateKey];
}
