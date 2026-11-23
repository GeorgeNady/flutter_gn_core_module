/// RequestOptions `extra` keys controlling per-endpoint networking behavior.
abstract final class NetworkRequestExtras {
  static const String skipAuth = 'core_skip_auth';
  static const String cachePolicy = 'core_cache_policy';
  static const String invalidateCacheTags = 'core_invalidate_cache_tags';
  static const String stripEmptyJson = 'core_strip_empty_json';
}
