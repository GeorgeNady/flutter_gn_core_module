/// Prevents redundant API calls for a given endpoint key within a cooldown window.
abstract interface class ApiRateLimiter {
  bool shouldFetch(String key, Duration timeout);

  void markFetched(String key);

  void reset(String key);

  void resetAll();
}
