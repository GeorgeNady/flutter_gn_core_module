import 'package:dio/dio.dart';

/// Contract for reading/writing authentication tokens.
abstract interface class TokenProvider {
  Future<String?> getAccessToken();

  Future<String?> getRefreshToken();

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  });

  Future<void> clearTokens();
}

/// Contract for refreshing an expired access token on 401 Unauthorized responses.
abstract interface class TokenRefresher {
  Future<String?> refreshToken();
}

/// Pluggable contract allowing consuming apps to attach custom headers per request
/// (e.g., `Screen-Name`, device metadata, correlation IDs, HMAC signatures).
abstract interface class HeadersProvider {
  Future<Map<String, String>> buildHeaders(RequestOptions options);
}
