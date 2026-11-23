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
