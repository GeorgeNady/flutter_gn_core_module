import 'package:pointycastle/export.dart' as pc;

/// RSA key pair wrapper holding PointyCastle public and private keys.
class RsaKeyPair {
  const RsaKeyPair({
    required this.publicKey,
    required this.privateKey,
  });

  final pc.RSAPublicKey publicKey;
  final pc.RSAPrivateKey privateKey;
}
