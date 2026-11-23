import 'dart:typed_data';

import 'package:core_utilities/core_utilities.dart';
import 'package:equatable/equatable.dart';

/// Domain-agnostic HTTP client configuration.
class NetworkConfig extends Equatable {
  const NetworkConfig({
    required this.baseUrl,
    this.environment = EnvironmentType.dev,
    this.connectTimeout = const Duration(seconds: 30),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(seconds: 30),
    this.defaultHeaders = const <String, String>{},
    this.enableLogging = false,
  });

  final String baseUrl;
  final EnvironmentType environment;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;
  final Map<String, String> defaultHeaders;
  final bool enableLogging;

  NetworkConfig copyWith({
    String? baseUrl,
    EnvironmentType? environment,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    Map<String, String>? defaultHeaders,
    bool? enableLogging,
  }) =>
      NetworkConfig(
        baseUrl: baseUrl ?? this.baseUrl,
        environment: environment ?? this.environment,
        connectTimeout: connectTimeout ?? this.connectTimeout,
        receiveTimeout: receiveTimeout ?? this.receiveTimeout,
        sendTimeout: sendTimeout ?? this.sendTimeout,
        defaultHeaders: defaultHeaders ?? this.defaultHeaders,
        enableLogging: enableLogging ?? this.enableLogging,
      );

  @override
  List<Object?> get props => [
        baseUrl,
        environment,
        connectTimeout,
        receiveTimeout,
        sendTimeout,
        defaultHeaders,
        enableLogging,
      ];
}

/// Abstract provider for environment-specific API & asset base URLs.
abstract interface class UrlsProvider {
  String get apiBaseUrl;

  String? get assetsBaseUrl;

  String? resolveUrl(String key);
}

/// Contract for loading PEM/DER trusted certificates or SHA-256 fingerprints.
abstract interface class CertificateProvider {
  Future<List<Uint8List>> getTrustedCertificates();

  Future<List<String>> getSha256Pins();
}

/// SSL/TLS pinning configuration wired into [DioFactory] on IO platforms.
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

  /// Lowercase hex SHA-256 digests of pinned DER X.509 certificates.
  final List<String> sha256CertPins;

  /// Optional PEM/DER bytes added to the `SecurityContext` on IO platforms.
  final List<Uint8List> trustedCertificates;

  /// Debug-only flag allowing self-signed certificates (never enable in production).
  final bool allowBadCertificates;

  @override
  List<Object?> get props => [
        enablePinning,
        pinnedHosts,
        sha256CertPins,
        allowBadCertificates,
      ];
}
