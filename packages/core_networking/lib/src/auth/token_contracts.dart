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
  /// Attempts to obtain a fresh access token. Returns the new access token
  /// if refresh succeeded, or `null` if the session can no longer be refreshed.
  Future<String?> refreshToken();
}

/// Pluggable contract allowing consuming apps to attach custom headers per request.
abstract interface class HeadersProvider {
  Future<Map<String, String>> buildHeaders(RequestOptions options);
}
