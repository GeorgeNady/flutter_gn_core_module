import 'dart:convert';

import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cache_models.dart';

/// Named DI qualifiers for selecting a specific [CachingManager] backend.
abstract final class CachingQualifiers {
  static const String secure = 'secure_caching_manager';
  static const String standard = 'standard_caching_manager';
  static const String inMemory = 'in_memory_caching_manager';
}

/// Unified key-value caching contract with optional TTL expiration.
abstract interface class CachingManager {
  Future<void> set(
    CacheKey key,
    String value, {
    Duration? ttl,
  });

  Future<String?> get(CacheKey key);

  Future<String> getOrDefault(CacheKey key, String defaultValue);

  Future<bool> containsKey(CacheKey key);

  Future<void> remove(CacheKey key);

  Future<void> clear();
}

/// Encrypted persistence implementation backed by [FlutterSecureStorage].
@Named(CachingQualifiers.secure)
@LazySingleton(as: CachingManager)
class SecureCachingManagerImpl implements CachingManager {
  const SecureCachingManagerImpl(
    @Named('core_persistence_secure_storage') this._storage,
    this._timeUtilsProvider,
  );

  final FlutterSecureStorage _storage;
  final TimeUtilsProvider _timeUtilsProvider;

  @override
  Future<void> set(CacheKey key, String value, {Duration? ttl}) async {
    final expiresAt = ttl != null
        ? _timeUtilsProvider.currentEpochMillis() + ttl.inMilliseconds
        : null;
    final entry = CacheEntry(value: value, expiresAtEpochMillis: expiresAt);
    await _storage.write(key: key.name, value: jsonEncode(entry.toJson()));
  }

  @override
  Future<String?> get(CacheKey key) async {
    final raw = await _storage.read(key: key.name);
    if (raw == null) return null;
    return _unwrap(key, raw);
  }

  @override
  Future<String> getOrDefault(CacheKey key, String defaultValue) async =>
      await get(key) ?? defaultValue;

  @override
  Future<bool> containsKey(CacheKey key) async => (await get(key)) != null;

  @override
  Future<void> remove(CacheKey key) => _storage.delete(key: key.name);

  @override
  Future<void> clear() => _storage.deleteAll();

  Future<String?> _unwrap(CacheKey key, String raw) async {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && decoded.containsKey('v')) {
        final entry = CacheEntry.fromJson(decoded);
        if (entry.isExpired(_timeUtilsProvider.currentEpochMillis())) {
          await remove(key);
          return null;
        }
        return entry.value;
      }
      return raw;
    } on FormatException {
      return raw;
    }
  }
}

/// Standard key-value persistence implementation backed by [SharedPreferences].
@Named(CachingQualifiers.standard)
@LazySingleton(as: CachingManager)
class StandardCachingManagerImpl implements CachingManager {
  StandardCachingManagerImpl(
    this._timeUtilsProvider, {
    SharedPreferences? preferences,
  }) : _preferences = preferences;

  final TimeUtilsProvider _timeUtilsProvider;
  SharedPreferences? _preferences;

  Future<SharedPreferences> _getPrefs() async =>
      _preferences ??= await SharedPreferences.getInstance();

  @override
  Future<void> set(CacheKey key, String value, {Duration? ttl}) async {
    final prefs = await _getPrefs();
    final expiresAt = ttl != null
        ? _timeUtilsProvider.currentEpochMillis() + ttl.inMilliseconds
        : null;
    final entry = CacheEntry(value: value, expiresAtEpochMillis: expiresAt);
    await prefs.setString(key.name, jsonEncode(entry.toJson()));
  }

  @override
  Future<String?> get(CacheKey key) async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(key.name);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && decoded.containsKey('v')) {
        final entry = CacheEntry.fromJson(decoded);
        if (entry.isExpired(_timeUtilsProvider.currentEpochMillis())) {
          await remove(key);
          return null;
        }
        return entry.value;
      }
      return raw;
    } on FormatException {
      return raw;
    }
  }

  @override
  Future<String> getOrDefault(CacheKey key, String defaultValue) async =>
      await get(key) ?? defaultValue;

  @override
  Future<bool> containsKey(CacheKey key) async => (await get(key)) != null;

  @override
  Future<void> remove(CacheKey key) async {
    final prefs = await _getPrefs();
    await prefs.remove(key.name);
  }

  @override
  Future<void> clear() async {
    final prefs = await _getPrefs();
    await prefs.clear();
  }
}

/// Lightweight in-memory [CachingManager] with TTL support (useful for session caching & tests).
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
