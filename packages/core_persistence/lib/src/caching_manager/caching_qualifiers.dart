/// Named DI qualifiers for selecting a specific `CachingManager` backend.
abstract final class CachingQualifiers {
  static const String secure = 'secure_caching_manager';
  static const String standard = 'standard_caching_manager';
  static const String inMemory = 'in_memory_caching_manager';
}
