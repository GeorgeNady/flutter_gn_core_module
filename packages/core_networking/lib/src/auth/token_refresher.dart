/// Contract for refreshing an expired access token on 401 Unauthorized responses.
abstract interface class TokenRefresher {
  Future<String?> refreshToken();
}
