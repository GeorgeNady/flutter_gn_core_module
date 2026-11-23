import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../config/ssl_configuration.dart';

/// Configures [Dio.httpClientAdapter] with [SslConfiguration] on IO platforms
/// (Android, iOS, macOS, Windows, Linux).
void configureDioSsl(Dio dio, SslConfiguration ssl) {
  final normalizedPins = ssl.sha256CertPins
      .map((p) => p.replaceAll(':', '').trim().toLowerCase())
      .toSet();
  final pinnedHosts = ssl.pinnedHosts.map((h) => h.toLowerCase()).toSet();

  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: () {
      SecurityContext? context;
      if (ssl.trustedCertificates.isNotEmpty) {
        context = SecurityContext(withTrustedRoots: !ssl.enablePinning);
        for (final certBytes in ssl.trustedCertificates) {
          context.setTrustedCertificatesBytes(certBytes);
        }
      }

      final client = HttpClient(context: context);
      if (ssl.allowBadCertificates && !ssl.enablePinning) {
        client.badCertificateCallback = (_, _, _) => true;
      }
      return client;
    },
    validateCertificate: ssl.enablePinning && normalizedPins.isNotEmpty
        ? (X509Certificate? cert, String host, int port) {
            if (pinnedHosts.isNotEmpty &&
                !pinnedHosts.contains(host.toLowerCase())) {
              return true;
            }
            if (cert == null) return false;
            final digestHex = sha256.convert(cert.der).toString().toLowerCase();
            return normalizedPins.contains(digestHex);
          }
        : null,
  );
}
