import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Contract for loading PEM/DER trusted certificates or SHA-256 SPKI pins.
abstract interface class CertificateProvider {
  Future<List<Uint8List>> getTrustedCertificates();

  Future<List<String>> getSha256Pins();
}

/// SSL/TLS pinning configuration passed to HTTP clients.
class SslConfiguration extends Equatable {
  const SslConfiguration({
    this.enablePinning = false,
    this.pinnedHosts = const <String>[],
    this.sha256Pins = const <String>[],
    this.allowBadCertificates = false,
  });

  final bool enablePinning;
  final List<String> pinnedHosts;
  final List<String> sha256Pins;
  final bool allowBadCertificates;

  @override
  List<Object?> get props => [
        enablePinning,
        pinnedHosts,
        sha256Pins,
        allowBadCertificates,
      ];
}
