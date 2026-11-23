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
