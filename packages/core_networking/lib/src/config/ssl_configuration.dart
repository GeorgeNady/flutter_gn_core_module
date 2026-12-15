import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// SSL/TLS pinning configuration wired into `DioFactory` on IO platforms.
class SslConfiguration extends Equatable {
  const SslConfiguration({
    this.enablePinning = false,
    this.pinnedHosts = const <String>[],
    this.sha256CertPins = const <String>[],
    this.trustedCertificates = const <Uint8List>[],
    this.allowBadCertificates = false,
  });

  final bool enablePinning;
  final List<String> pinnedHosts;
  final List<String> sha256CertPins;
  final List<Uint8List> trustedCertificates;
  final bool allowBadCertificates;

  @override
  List<Object?> get props => [
        enablePinning,
        pinnedHosts,
        sha256CertPins,
        trustedCertificates,
        allowBadCertificates,
      ];
}
