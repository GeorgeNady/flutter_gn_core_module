import 'dart:convert';

import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../models/cache_entry.dart';
import '../models/cache_key.dart';
import 'caching_manager.dart';
import 'caching_qualifiers.dart';

/// Encrypted persistence backed by [FlutterSecureStorage].
@Named(CachingQualifiers.secure)
@LazySingleton(as: CachingManager)
class SecureCachingManagerImpl implements CachingManager {
  const SecureCachingManagerImpl(
    this._storage,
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
