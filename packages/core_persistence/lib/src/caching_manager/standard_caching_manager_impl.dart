import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'base_caching_manager.dart';
import 'caching_manager.dart';
import 'caching_qualifiers.dart';

/// Standard (non-sensitive) persistence backed by [SharedPreferencesAsync].
@Named(CachingQualifiers.standard)
@LazySingleton(as: CachingManager)
class StandardCachingManagerImpl extends BaseCachingManager {
  StandardCachingManagerImpl(
    this._prefs,
    super.clock, {
    super.keyPrefix,
  });

  @factoryMethod
  factory StandardCachingManagerImpl.di(
    SharedPreferencesAsync prefs,
    Clock clock,
  ) =>
      StandardCachingManagerImpl(prefs, clock);

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> readRaw(String storageKey) => _prefs.getString(storageKey);

  @override
  Future<void> writeRaw(String storageKey, String encodedValue) =>
      _prefs.setString(storageKey, encodedValue);

  @override
  Future<void> deleteRaw(String storageKey) => _prefs.remove(storageKey);

  @override
  Future<void> clearNamespaced() async {
    final keys = await _prefs.getKeys();
    final owned = keys.where((k) => k.startsWith(keyPrefix)).toSet();
    if (owned.isNotEmpty) {
      await _prefs.clear(allowList: owned);
    }
  }
}
