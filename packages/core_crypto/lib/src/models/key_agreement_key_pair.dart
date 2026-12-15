import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Library-agnostic X25519 key agreement key pair holding raw key bytes.
class KeyAgreementKeyPair extends Equatable {
  const KeyAgreementKeyPair({
    required this.publicKeyBytes,
    required this.privateKeyBytes,
  });

  final Uint8List publicKeyBytes;
  final Uint8List privateKeyBytes;

  @override
  List<Object?> get props => [publicKeyBytes, privateKeyBytes];
}
