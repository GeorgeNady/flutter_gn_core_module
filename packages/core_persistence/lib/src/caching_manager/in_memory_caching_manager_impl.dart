import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

import '../models/cache_entry.dart';
import '../models/cache_key.dart';
import 'caching_manager.dart';
import 'caching_qualifiers.dart';

/// Ephemeral in-memory [CachingManager] with TTL support.
@Named(CachingQualifiers.inMemory)
@LazySingleton(as: CachingManager)
class InMemoryCachingManagerImpl implements CachingManager {
  InMemoryCachingManagerImpl(this._timeUtilsProvider);

  final TimeUtilsProvider _timeUtilsProvider;
  final Map<String, CacheEntry> _entries = <String, CacheEntry>{};

  @override
  Future<void> set(CacheKey key, String value, {Duration? ttl}) async {
    final expiresAt = ttl != null
        ? _timeUtilsProvider.currentEpochMillis() + ttl.inMilliseconds
        : null;
    _entries[key.name] =
        CacheEntry(value: value, expiresAtEpochMillis: expiresAt);
  }

  @override
  Future<String?> get(CacheKey key) async {
    final entry = _entries[key.name];
    if (entry == null) return null;
    if (entry.isExpired(_timeUtilsProvider.currentEpochMillis())) {
      _entries.remove(key.name);
      return null;
    }
    return entry.value;
  }

  @override
  Future<String> getOrDefault(CacheKey key, String defaultValue) async =>
      await get(key) ?? defaultValue;

  @override
  Future<bool> containsKey(CacheKey key) async => (await get(key)) != null;

  @override
  Future<void> remove(CacheKey key) async {
    _entries.remove(key.name);
  }

  @override
  Future<void> clear() async {
    _entries.clear();
  }
}
