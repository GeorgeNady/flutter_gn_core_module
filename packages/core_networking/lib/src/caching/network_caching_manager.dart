import 'dart:convert';

import 'package:core_persistence/core_persistence.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// Per-request caching configuration attached via `RequestOptions.extra[NetworkRequestExtras.cachePolicy]`.
class NetworkCachePolicy extends Equatable {
  const NetworkCachePolicy({
    required this.ttl,
    this.tags = const <String>[],
    this.forceRefresh = false,
  });

  final Duration ttl;
  final List<String> tags;
  final bool forceRefresh;

  @override
  List<Object?> get props => [ttl, tags, forceRefresh];
}

/// Manages HTTP response caching with TTL and tag-based invalidation.
abstract interface class NetworkCachingManager {
  Future<Object?> get(String cacheKey);

  Future<void> put({
    required String cacheKey,
    required Object? data,
    required Duration ttl,
    List<String> tags = const <String>[],
  });

  Future<void> invalidateKey(String cacheKey);

  Future<void> invalidateTags(Iterable<String> tags);

  Future<void> clearAll();
}

@LazySingleton(as: NetworkCachingManager)
class NetworkCachingManagerImpl implements NetworkCachingManager {
  NetworkCachingManagerImpl(
    @Named(CachingQualifiers.inMemory) this._cachingManager,
  );

  final CachingManager _cachingManager;
  final Map<String, Set<String>> _tagIndex = <String, Set<String>>{};

  static String buildCacheKey({
    required String method,
    required Uri uri,
  }) =>
      'net_cache_${method.toUpperCase()}_${uri.toString()}';

  @override
  Future<Object?> get(String cacheKey) async {
    final raw = await _cachingManager.get(CacheKey(cacheKey));
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } on FormatException {
      return raw;
    }
  }

  @override
  Future<void> put({
    required String cacheKey,
    required Object? data,
    required Duration ttl,
    List<String> tags = const <String>[],
  }) async {
    final encoded = jsonEncode(data);
    await _cachingManager.set(CacheKey(cacheKey), encoded, ttl: ttl);
    for (final tag in tags) {
      (_tagIndex[tag] ??= <String>{}).add(cacheKey);
    }
  }

  @override
  Future<void> invalidateKey(String cacheKey) async {
    await _cachingManager.remove(CacheKey(cacheKey));
    for (final keys in _tagIndex.values) {
      keys.remove(cacheKey);
    }
  }

  @override
  Future<void> invalidateTags(Iterable<String> tags) async {
    for (final tag in tags) {
      final keys = _tagIndex.remove(tag);
      if (keys == null) continue;
      for (final key in keys) {
        await _cachingManager.remove(CacheKey(key));
      }
    }
  }

  @override
  Future<void> clearAll() async {
    _tagIndex.clear();
    await _cachingManager.clear();
  }
}
