import 'dart:convert';

import 'package:core_utilities/core_utilities.dart';
import 'package:meta/meta.dart';

import '../models/cache_entry_codec.dart';
import '../models/cache_key.dart';
import 'caching_manager.dart';

/// Shared template-method base for [CachingManager] backends handling
/// key namespacing, collision-safe TTL envelopes, and typed value codecs.
abstract class BaseCachingManager implements CachingManager {
  BaseCachingManager(
    this._clock, {
    this.keyPrefix = defaultKeyPrefix,
  });

  static const String defaultKeyPrefix = 'core_cache:';

  final Clock _clock;

  /// Namespace prepended to every stored key so [clear] only wipes entries
  /// owned by this manager.
  final String keyPrefix;

  @protected
  String storageKey(CacheKey key) => '$keyPrefix${key.name}';

  @protected
  Future<String?> readRaw(String storageKey);

  @protected
  Future<void> writeRaw(String storageKey, String encodedValue);

  @protected
  Future<void> deleteRaw(String storageKey);

  @protected
  Future<void> clearNamespaced();

  @override
  Future<void> set(CacheKey key, String value, {Duration? ttl}) {
    final expiresAt = ttl != null
        ? _clock.currentEpochMillis() + ttl.inMilliseconds
        : null;
    final encoded = CacheEntryCodec.encode(
      value,
      expiresAtEpochMillis: expiresAt,
    );
    return writeRaw(storageKey(key), encoded);
  }

  @override
  Future<String?> get(CacheKey key) async {
    final fullKey = storageKey(key);
    final raw = await readRaw(fullKey);
    if (raw == null) return null;

    final entry = CacheEntryCodec.decode(raw);
    if (entry.isExpired(_clock.currentEpochMillis())) {
      await deleteRaw(fullKey);
      return null;
    }
    return entry.value;
  }

  @override
  Future<String> getOrDefault(CacheKey key, String defaultValue) async =>
      (await get(key)) ?? defaultValue;

  @override
  Future<void> setInt(CacheKey key, int value, {Duration? ttl}) =>
      set(key, value.toString(), ttl: ttl);

  @override
  Future<int?> getInt(CacheKey key) async {
    final raw = await get(key);
    return raw == null ? null : int.tryParse(raw);
  }

  @override
  Future<void> setDouble(CacheKey key, double value, {Duration? ttl}) =>
      set(key, value.toString(), ttl: ttl);

  @override
  Future<double?> getDouble(CacheKey key) async {
    final raw = await get(key);
    return raw == null ? null : double.tryParse(raw);
  }

  @override
  Future<void> setBool(CacheKey key, bool value, {Duration? ttl}) =>
      set(key, value ? 'true' : 'false', ttl: ttl);

  @override
  Future<bool?> getBool(CacheKey key) async {
    final raw = await get(key);
    if (raw == 'true') return true;
    if (raw == 'false') return false;
    return null;
  }

  @override
  Future<void> setStringList(
    CacheKey key,
    List<String> value, {
    Duration? ttl,
  }) =>
      set(key, jsonEncode(value), ttl: ttl);

  @override
  Future<List<String>?> getStringList(CacheKey key) async {
    final raw = await get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList(growable: false);
      }
    } on Object {
      return null;
    }
    return null;
  }

  @override
  Future<void> setJson(
    CacheKey key,
    Map<String, dynamic> value, {
    Duration? ttl,
  }) =>
      set(key, jsonEncode(value), ttl: ttl);

  @override
  Future<Map<String, dynamic>?> getJson(CacheKey key) async {
    final raw = await get(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } on Object {
      return null;
    }
    return null;
  }

  @override
  Future<bool> containsKey(CacheKey key) async => (await get(key)) != null;

  @override
  Future<void> remove(CacheKey key) => deleteRaw(storageKey(key));

  @override
  Future<void> clear() => clearNamespaced();
}
