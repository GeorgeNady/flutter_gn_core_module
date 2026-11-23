import 'package:equatable/equatable.dart';

/// Exception representing a failed network or API operation.
class NetworkException implements Exception {
  const NetworkException(
    this.message, {
    this.statusCode,
    this.cause,
    this.stackTrace,
  });

  final String message;
  final int? statusCode;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() =>
      'NetworkException(statusCode: $statusCode, message: $message'
      '${cause != null ? ', cause: $cause' : ''})';
}

/// Sealed hierarchy categorizing transport, server, business, and security errors.
sealed class NetworkError extends Equatable {
  const NetworkError();

  @override
  List<Object?> get props => [];
}

enum NetworkConnectionErrorType {
  badGateway,
  unauthorized,
  forbidden,
  notFound,
  gatewayTimeout,
  noInternetConnection,
  wafBlocked,
  serviceUnavailable,
  tooManyRequests,
}

final class NetworkConnectionError extends NetworkError {
  const NetworkConnectionError(this.type);

  final NetworkConnectionErrorType type;

  @override
  List<Object?> get props => [type];
}

final class BusinessNetworkError extends NetworkError {
  const BusinessNetworkError({this.code, this.message});

  final String? code;
  final String? message;

  @override
  List<Object?> get props => [code, message];
}

enum GeneralNetworkErrorType {
  wrongClockSettings,
  hmacSignatureFailure,
  sslPinningFailure,
}

final class GeneralNetworkError extends NetworkError {
  const GeneralNetworkError(this.type);

  final GeneralNetworkErrorType type;

  @override
  List<Object?> get props => [type];
}

enum OtherNetworkErrorType {
  illegalJsonBodyError,
  cancelled,
  otherError,
}

final class OtherNetworkError extends NetworkError {
  const OtherNetworkError(this.type);

  final OtherNetworkErrorType type;

  @override
  List<Object?> get props => [type];
}

/// API message field that may arrive as a plain [String], map, or list.
class FlexibleMessage extends Equatable {
  const FlexibleMessage({
    this.text,
    this.details = const <String, dynamic>{},
  });

  final String? text;
  final Map<String, dynamic> details;

  factory FlexibleMessage.fromJson(Object? json) {
    if (json == null) return const FlexibleMessage();
    if (json is String) return FlexibleMessage(text: json);
    if (json is Map<String, dynamic>) {
      final rawText = json['message'] ?? json['text'] ?? json['description'];
      return FlexibleMessage(
        text: rawText?.toString(),
        details: Map<String, dynamic>.unmodifiable(json),
      );
    }
    if (json is List) {
      return FlexibleMessage(text: json.map((e) => e.toString()).join(', '));
    }
    return FlexibleMessage(text: json.toString());
  }

  Object? toJson() => details.isNotEmpty ? details : text;

  @override
  List<Object?> get props => [text, details];
}

/// Standard API error payload returned by backend services.
class ErrorResponse extends Equatable {
  const ErrorResponse({
    this.code,
    this.errorCode,
    this.message,
    this.errors = const <String, String>{},
    this.rawBody,
  });

  final int? code;
  final String? errorCode;
  final FlexibleMessage? message;
  final Map<String, String> errors;
  final Map<String, dynamic>? rawBody;

  String? get displayMessage => message?.text;

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    final rawErrors = json['errors'];
    final parsedErrors = <String, String>{};
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value is List) {
          parsedErrors[key.toString()] =
              value.map((e) => e.toString()).join(', ');
        } else if (value != null) {
          parsedErrors[key.toString()] = value.toString();
        }
      });
    }

    final rawCode = json['code'] ?? json['businessCode'] ?? json['statusCode'];
    return ErrorResponse(
      code: rawCode is int ? rawCode : int.tryParse(rawCode?.toString() ?? ''),
      errorCode: (json['errorCode'] ?? json['error_code'])?.toString(),
      message: json.containsKey('message')
          ? FlexibleMessage.fromJson(json['message'])
          : null,
      errors: Map<String, String>.unmodifiable(parsedErrors),
      rawBody: Map<String, dynamic>.unmodifiable(json),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (code != null) 'code': code,
        if (errorCode != null) 'errorCode': errorCode,
        if (message != null) 'message': message!.toJson(),
        if (errors.isNotEmpty) 'errors': errors,
      };

  @override
  List<Object?> get props => [code, errorCode, message, errors];
}

/// Default domain-agnostic API response envelope.
class CoreResponse<T> extends Equatable {
  const CoreResponse({
    this.code,
    this.data,
    this.message,
    this.errors = const <String, String>{},
  });

  final int? code;
  final T? data;
  final FlexibleMessage? message;
  final Map<String, String> errors;

  factory CoreResponse.fromJson(
    Map<String, dynamic> json,
    T? Function(Object? json) fromJsonT,
  ) {
    final rawCode = json['code'] ?? json['businessCode'] ?? json['statusCode'];
    final rawErrors = json['errors'];
    final parsedErrors = <String, String>{};
    if (rawErrors is Map) {
      rawErrors.forEach((k, v) {
        if (v != null) parsedErrors[k.toString()] = v.toString();
      });
    }

    return CoreResponse<T>(
      code: rawCode is int ? rawCode : int.tryParse(rawCode?.toString() ?? ''),
      data: json.containsKey('data') && json['data'] != null
          ? fromJsonT(json['data'])
          : null,
      message: json.containsKey('message')
          ? FlexibleMessage.fromJson(json['message'])
          : null,
      errors: Map<String, String>.unmodifiable(parsedErrors),
    );
  }

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      <String, dynamic>{
        if (code != null) 'code': code,
        if (data != null) 'data': toJsonT(data as T),
        if (message != null) 'message': message!.toJson(),
        if (errors.isNotEmpty) 'errors': errors,
      };

  @override
  List<Object?> get props => [code, data, message, errors];
}

/// Sealed transport-layer result returned by network calls.
sealed class RestResult<T> extends Equatable {
  const RestResult();

  bool get isSuccess => this is RestResultSuccess<T>;
  bool get isFailure => this is RestResultFailure<T>;

  R fold<R>({
    required R Function(RestResultSuccess<T> success) onSuccess,
    required R Function(RestResultFailure<T> failure) onFailure,
  }) =>
      switch (this) {
        final RestResultSuccess<T> s => onSuccess(s),
        final RestResultFailure<T> f => onFailure(f),
      };

  RestResult<R> map<R>(R? Function(T? value) transform) => switch (this) {
        final RestResultSuccess<T> s => RestResultSuccess<R>(
            code: s.code,
            value: transform(s.value),
            message: s.message,
          ),
        final RestResultFailure<T> f => f.cast<R>(),
      };
}

final class RestResultSuccess<T> extends RestResult<T> {
  const RestResultSuccess({
    this.code,
    this.value,
    this.message,
  });

  final int? code;
  final T? value;
  final String? message;

  @override
  List<Object?> get props => [code, value, message];
}

final class RestResultFailure<T> extends RestResult<T> {
  const RestResultFailure({
    this.code,
    this.errorBody,
    required this.errorType,
    this.localizedErrorMessage,
    required this.errorReason,
    required this.exception,
  });

  final int? code;
  final ErrorResponse? errorBody;
  final NetworkError errorType;
  final String? localizedErrorMessage;
  final String errorReason;
  final Exception exception;

  RestResultFailure<R> cast<R>() => RestResultFailure<R>(
        code: code,
        errorBody: errorBody,
        errorType: errorType,
        localizedErrorMessage: localizedErrorMessage,
        errorReason: errorReason,
        exception: exception,
      );

  @override
  List<Object?> get props => [
        code,
        errorBody,
        errorType,
        localizedErrorMessage,
        errorReason,
        exception,
      ];
}

/// Sealed transport result for API calls returning a strongly typed error body [E].
sealed class RestErrorResult<T, E> extends Equatable {
  const RestErrorResult();

  bool get isSuccess => this is RestErrorResultSuccess<T, E>;
  bool get isFailure => this is RestErrorResultFailure<T, E>;

  R fold<R>({
    required R Function(RestErrorResultSuccess<T, E> success) onSuccess,
    required R Function(RestErrorResultFailure<T, E> failure) onFailure,
  }) =>
      switch (this) {
        final RestErrorResultSuccess<T, E> s => onSuccess(s),
        final RestErrorResultFailure<T, E> f => onFailure(f),
      };
}

final class RestErrorResultSuccess<T, E> extends RestErrorResult<T, E> {
  const RestErrorResultSuccess({this.code, this.value});

  final int? code;
  final T? value;

  @override
  List<Object?> get props => [code, value];
}

final class RestErrorResultFailure<T, E> extends RestErrorResult<T, E> {
  const RestErrorResultFailure({
    this.code,
    this.errorBody,
    required this.errorType,
    this.localizedErrorMessage,
    required this.errorReason,
    required this.exception,
  });

  final int? code;
  final E? errorBody;
  final NetworkError errorType;
  final String? localizedErrorMessage;
  final String errorReason;
  final Exception exception;

  RestErrorResultFailure<R, E> cast<R>() => RestErrorResultFailure<R, E>(
        code: code,
        errorBody: errorBody,
        errorType: errorType,
        localizedErrorMessage: localizedErrorMessage,
        errorReason: errorReason,
        exception: exception,
      );

  @override
  List<Object?> get props => [
        code,
        errorBody,
        errorType,
        localizedErrorMessage,
        errorReason,
        exception,
      ];
}

/// Recursively strips empty strings (and optionally nulls/empty collections) from JSON payloads.
class EmptyJsonValueStripper {
  const EmptyJsonValueStripper({
    this.stripNulls = false,
    this.stripEmptyStrings = true,
    this.stripWhitespaceOnlyStrings = false,
    this.stripEmptyCollections = false,
  });

  final bool stripNulls;
  final bool stripEmptyStrings;
  final bool stripWhitespaceOnlyStrings;
  final bool stripEmptyCollections;

  Object? strip(Object? value) {
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((rawKey, rawVal) {
        final cleaned = strip(rawVal);
        if (!_shouldDrop(cleaned)) {
          result[rawKey.toString()] = cleaned;
        }
      });
      return result;
    }
    if (value is List) {
      final result = <dynamic>[];
      for (final item in value) {
        final cleaned = strip(item);
        if (!_shouldDrop(cleaned)) {
          result.add(cleaned);
        }
      }
      return result;
    }
    return value;
  }

  bool _shouldDrop(Object? value) {
    if (value == null) return stripNulls;
    if (value is String) {
      if (stripWhitespaceOnlyStrings) return value.trim().isEmpty;
      if (stripEmptyStrings) return value.isEmpty;
    }
    if (stripEmptyCollections) {
      if (value is Map && value.isEmpty) return true;
      if (value is List && value.isEmpty) return true;
    }
    return false;
  }
}
