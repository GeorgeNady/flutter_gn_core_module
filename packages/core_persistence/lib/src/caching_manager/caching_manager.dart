import '../models/cache_key.dart';

/// Unified key-value persistence contract with optional TTL expiration.
abstract interface class CachingManager {
  Future<void> set(CacheKey key, String value, {Duration? ttl});

  Future<String?> get(CacheKey key);

  Future<String> getOrDefault(CacheKey key, String defaultValue);

  Future<bool> containsKey(CacheKey key);

  Future<void> remove(CacheKey key);

  Future<void> clear();
}
