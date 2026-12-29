import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import 'base_caching_manager.dart';
import 'caching_manager.dart';
import 'caching_qualifiers.dart';

/// Hardware-backed secure persistence powered by [FlutterSecureStorage].
@Named(CachingQualifiers.secure)
@LazySingleton(as: CachingManager)
class SecureCachingManagerImpl extends BaseCachingManager {
  SecureCachingManagerImpl(
    this._storage,
    super.clock, {
    super.keyPrefix,
  });

  @factoryMethod
  factory SecureCachingManagerImpl.di(
    FlutterSecureStorage storage,
    Clock clock,
  ) =>
      SecureCachingManagerImpl(storage, clock);

  /// Sentinel string returned by `flutter_secure_storage` v10+ on Android
  /// when `resetOnError` wipes storage after a Keystore/decryption failure.
  static const String _androidResetSentinel = 'Data has been reset';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readRaw(String storageKey) async {
    final value = await _storage.read(key: storageKey);
    if (value == _androidResetSentinel) return null;
    return value;
  }

  @override
  Future<void> writeRaw(String storageKey, String encodedValue) =>
      _storage.write(key: storageKey, value: encodedValue);

  @override
  Future<void> deleteRaw(String storageKey) => _storage.delete(key: storageKey);

  @override
  Future<void> clearNamespaced() async {
    final allEntries = await _storage.readAll();
    for (final key in allEntries.keys) {
      if (key.startsWith(keyPrefix)) {
        await _storage.delete(key: key);
      }
    }
  }
}
