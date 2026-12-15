import 'dart:convert';

import 'package:injectable/injectable.dart';

import '../models/error_response.dart';
import '../models/network_error.dart';
import 'error_response_parser.dart';

/// Default JSON error-body parser translating common `{ code, errorCode, message, errors }`
/// payloads into [BusinessNetworkError], [ClientNetworkError], or [ServerNetworkError].
@LazySingleton(as: ErrorResponseParser)
class DefaultErrorResponseParser implements ErrorResponseParser {
  const DefaultErrorResponseParser();

  @override
  NetworkError? parseErrorResponse({
    required int? statusCode,
    required dynamic responseData,
  }) {
    final map = _tryDecodeMap(responseData);
    if (map == null) return null;

    final errorResponse = ErrorResponse.fromJson(map);
    final effectiveStatus = statusCode ?? errorResponse.code;
    final message = errorResponse.displayMessage;

    if (effectiveStatus != null && effectiveStatus >= 500) {
      return ServerNetworkError(
        statusCode: effectiveStatus,
        message: message,
        rawBody: map,
      );
    }

    if (errorResponse.errorCode != null &&
        errorResponse.errorCode!.isNotEmpty) {
      return BusinessNetworkError(
        code: errorResponse.errorCode!,
        message: message,
        statusCode: effectiveStatus,
        fieldErrors: errorResponse.errors,
        rawBody: map,
      );
    }

    if (effectiveStatus != null &&
        effectiveStatus >= 400 &&
        effectiveStatus < 500) {
      return ClientNetworkError(
        statusCode: effectiveStatus,
        message: message,
        errorCode: errorResponse.errorCode,
        fieldErrors: errorResponse.errors,
        rawBody: map,
      );
    }

    return null;
  }

  Map<String, dynamic>? _tryDecodeMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.trim().startsWith('{')) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } on Object {
        return null;
      }
    }
    return null;
  }
}
