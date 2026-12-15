import '../models/cache_key.dart';

/// Unified typed key-value persistence contract with optional TTL expiration.
abstract interface class CachingManager {
  Future<void> set(CacheKey key, String value, {Duration? ttl});
  Future<String?> get(CacheKey key);
  Future<String> getOrDefault(CacheKey key, String defaultValue);

  Future<void> setInt(CacheKey key, int value, {Duration? ttl});
  Future<int?> getInt(CacheKey key);

  Future<void> setDouble(CacheKey key, double value, {Duration? ttl});
  Future<double?> getDouble(CacheKey key);

  Future<void> setBool(CacheKey key, bool value, {Duration? ttl});
  Future<bool?> getBool(CacheKey key);

  Future<void> setStringList(CacheKey key, List<String> value, {Duration? ttl});
  Future<List<String>?> getStringList(CacheKey key);

  Future<void> setJson(
    CacheKey key,
    Map<String, dynamic> value, {
    Duration? ttl,
  });
  Future<Map<String, dynamic>?> getJson(CacheKey key);

  Future<bool> containsKey(CacheKey key);
  Future<void> remove(CacheKey key);
  Future<void> clear();
}
