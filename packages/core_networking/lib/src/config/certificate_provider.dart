import 'dart:typed_data';

/// Contract for loading PEM/DER trusted certificates or SHA-256 fingerprints.
abstract interface class CertificateProvider {
  Future<List<Uint8List>> getTrustedCertificates();

  Future<List<String>> getSha256Pins();
}
