/// Standard HTTP status codes used by network error parsers and interceptors.
abstract final class HttpErrorCode {
  static const int badRequest = 400;
  static const int unauthorized = 401;
  static const int forbidden = 403;
  static const int notFound = 404;
  static const int requestTimeout = 408;
  static const int conflict = 409;
  static const int unprocessableEntity = 422;
  static const int tooManyRequests = 429;
  static const int internalServerError = 500;
  static const int badGateway = 502;
  static const int serviceUnavailable = 503;
  static const int gatewayTimeout = 504;
}

/// Common HTTP header keys.
abstract final class ApiHeaderKey {
  static const String authorization = 'Authorization';
  static const String acceptLanguage = 'Accept-Language';
  static const String screenName = 'Screen-Name';
  static const String contentType = 'Content-Type';
  static const String accept = 'Accept';
}

/// RequestOptions `extra` keys controlling per-endpoint networking behavior.
abstract final class NetworkRequestExtras {
  static const String skipAuth = 'core_skip_auth';
  static const String cachePolicy = 'core_cache_policy';
  static const String invalidateCacheTags = 'core_invalidate_cache_tags';
  static const String stripEmptyJson = 'core_strip_empty_json';
}

/// Global error codes emitted on `GlobalErrorSender` by networking interceptors.
abstract final class NetworkGlobalErrorCodes {
  static const String sessionExpired = 'NETWORK_SESSION_EXPIRED';
}
