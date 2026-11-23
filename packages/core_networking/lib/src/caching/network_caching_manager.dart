import 'dart:convert';

import 'package:core_utilities/core_utilities.dart';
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

class _CachedResponseEntry {
  const _CachedResponseEntry({
    required this.encodedJson,
    required this.expiresAtEpochMillis,
  });

  final String encodedJson;
  final int expiresAtEpochMillis;
}

/// Self-contained HTTP response cache manager with TTL & tag-based invalidation
/// (no dependency on `core_persistence`).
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
  NetworkCachingManagerImpl(this._timeUtilsProvider);

  final TimeUtilsProvider _timeUtilsProvider;
  final Map<String, _CachedResponseEntry> _entries =
      <String, _CachedResponseEntry>{};
  final Map<String, Set<String>> _tagIndex = <String, Set<String>>{};

  static String buildCacheKey({
    required String method,
    required Uri uri,
  }) =>
      'net_cache_${method.toUpperCase()}_${uri.toString()}';

  @override
  Future<Object?> get(String cacheKey) async {
    final entry = _entries[cacheKey];
    if (entry == null) return null;
    if (_timeUtilsProvider.currentEpochMillis() >= entry.expiresAtEpochMillis) {
      await invalidateKey(cacheKey);
      return null;
    }
    try {
      return jsonDecode(entry.encodedJson);
    } on FormatException {
      return entry.encodedJson;
    }
  }

  @override
  Future<void> put({
    required String cacheKey,
    required Object? data,
    required Duration ttl,
    List<String> tags = const <String>[],
  }) async {
    final expiresAt =
        _timeUtilsProvider.currentEpochMillis() + ttl.inMilliseconds;
    _entries[cacheKey] = _CachedResponseEntry(
      encodedJson: jsonEncode(data),
      expiresAtEpochMillis: expiresAt,
    );
    for (final tag in tags) {
      (_tagIndex[tag] ??= <String>{}).add(cacheKey);
    }
  }

  @override
  Future<void> invalidateKey(String cacheKey) async {
    _entries.remove(cacheKey);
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
        _entries.remove(key);
      }
    }
  }

  @override
  Future<void> clearAll() async {
    _entries.clear();
    _tagIndex.clear();
  }
}
