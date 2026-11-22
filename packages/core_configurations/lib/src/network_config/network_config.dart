import 'package:equatable/equatable.dart';

import '../enums/environment_type.dart';

/// Domain-agnostic HTTP client configuration consumed by `core_networking`.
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

/// Abstract provider for environment-specific base & asset URLs.
abstract interface class UrlsProvider {
  String get apiBaseUrl;

  String? get assetsBaseUrl;

  String? resolveUrl(String key);
}

/// Generic JWT configuration parameters.
class JwtConfig extends Equatable {
  const JwtConfig({
    required this.issuer,
    this.audience,
    this.expiration = const Duration(minutes: 15),
    this.algorithm = 'HS256',
  });

  final String issuer;
  final String? audience;
  final Duration expiration;
  final String algorithm;

  @override
  List<Object?> get props => [issuer, audience, expiration, algorithm];
}

/// Generic session header contract (replaces domain-specific UserSessionInHeader).
abstract interface class SessionHeaderProvider {
  Future<Map<String, String>> getSessionHeaders();
}
