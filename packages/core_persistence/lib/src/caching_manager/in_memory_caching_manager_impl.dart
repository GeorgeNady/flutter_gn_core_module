import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

import 'base_caching_manager.dart';
import 'caching_manager.dart';
import 'caching_qualifiers.dart';

/// Process-lifetime in-memory persistence backed by a [Map].
@Named(CachingQualifiers.inMemory)
@LazySingleton(as: CachingManager)
class InMemoryCachingManagerImpl extends BaseCachingManager {
  InMemoryCachingManagerImpl(
    super.clock, {
    super.keyPrefix,
  });

  @factoryMethod
  factory InMemoryCachingManagerImpl.di(Clock clock) =>
      InMemoryCachingManagerImpl(clock);

  final Map<String, String> _store = <String, String>{};

  @override
  Future<String?> readRaw(String storageKey) async => _store[storageKey];

  @override
  Future<void> writeRaw(String storageKey, String encodedValue) async {
    _store[storageKey] = encodedValue;
  }

  @override
  Future<void> deleteRaw(String storageKey) async {
    _store.remove(storageKey);
  }

  @override
  Future<void> clearNamespaced() async {
    _store.removeWhere((key, _) => key.startsWith(keyPrefix));
  }
}
