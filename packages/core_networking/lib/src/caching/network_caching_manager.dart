/// Self-contained HTTP response cache manager with TTL & tag-based invalidation.
abstract interface class NetworkCachingManager {
  Future<Object?> get(String cacheKey);

  Future<void> put({
    required String cacheKey,
    required Object? data,
    required Duration ttl,
    List<String> tags = const <String>[],
  });

  Future<void> invalidateKey(String cacheKey);

  Future<void> invalidateTags(Iterable<String> tags);

  Future<void> clearAll();
}
