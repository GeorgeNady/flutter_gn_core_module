import 'dart:convert';

import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cache_entry.dart';
import '../models/cache_key.dart';
import 'caching_manager.dart';
import 'caching_qualifiers.dart';

/// Standard key-value persistence backed by [SharedPreferences].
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
