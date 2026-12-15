import 'package:equatable/equatable.dart';

/// Domain-agnostic HTTP client configuration.
class NetworkConfig extends Equatable {
  const NetworkConfig({
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 30),
    this.receiveTimeout = const Duration(seconds: 30),
    this.sendTimeout = const Duration(seconds: 30),
    this.defaultHeaders = const <String, String>{},
    this.enableLogging = false,
    this.logRequestHeader = false,
    this.logRequestBody = false,
    this.logResponseHeader = false,
    this.logResponseBody = true,
  });

  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration sendTimeout;
  final Map<String, String> defaultHeaders;
  final bool enableLogging;

  /// Defaults to `false` to prevent accidental logging of sensitive headers
  /// such as `Authorization` or cookies.
  final bool logRequestHeader;
  final bool logRequestBody;
  final bool logResponseHeader;
  final bool logResponseBody;

  NetworkConfig copyWith({
    String? baseUrl,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    Map<String, String>? defaultHeaders,
    bool? enableLogging,
    bool? logRequestHeader,
    bool? logRequestBody,
    bool? logResponseHeader,
    bool? logResponseBody,
  }) =>
      NetworkConfig(
        baseUrl: baseUrl ?? this.baseUrl,
        connectTimeout: connectTimeout ?? this.connectTimeout,
        receiveTimeout: receiveTimeout ?? this.receiveTimeout,
        sendTimeout: sendTimeout ?? this.sendTimeout,
        defaultHeaders: defaultHeaders ?? this.defaultHeaders,
        enableLogging: enableLogging ?? this.enableLogging,
        logRequestHeader: logRequestHeader ?? this.logRequestHeader,
        logRequestBody: logRequestBody ?? this.logRequestBody,
        logResponseHeader: logResponseHeader ?? this.logResponseHeader,
        logResponseBody: logResponseBody ?? this.logResponseBody,
      );

  @override
  List<Object?> get props => [
        baseUrl,
        connectTimeout,
        receiveTimeout,
        sendTimeout,
        defaultHeaders,
        enableLogging,
        logRequestHeader,
        logRequestBody,
        logResponseHeader,
        logResponseBody,
      ];
}
