# Changelog

All notable changes to `core_persistence` will be documented in this file.

## [0.1.0] - 2026-11-22

### Added
- `CachingManager` interface with `SecureCachingManagerImpl`, `StandardCachingManagerImpl`, and `InMemoryCachingManagerImpl`.
- `CacheKey` and `CacheEntry` with TTL expiration.
- `ApiRateLimiter` and `BiometricSessionHolder`.
- `CorePersistencePackageModule` injectable microPackage.
