# `core_persistence`

Single-responsibility local key-value persistence layer with TTL expiration.

## Key Components
- `CachingManager` — Unified async key-value contract (`set`, `get`, `getOrDefault`, `containsKey`, `remove`, `clear`)
- `SecureCachingManagerImpl` (`@Named(CachingQualifiers.secure)`) — Encrypted storage using modern `FlutterSecureStorage` platform defaults
- `StandardCachingManagerImpl` (`@Named(CachingQualifiers.standard)`) — General storage via `SharedPreferences`
- `InMemoryCachingManagerImpl` (`@Named(CachingQualifiers.inMemory)`) — Ephemeral TTL cache
- `CacheKey` & `CacheEntry` — Extensible domain-agnostic cache key & TTL wrapper

## DI Registration
Include `ExternalModule(CorePersistencePackageModule)` in your app's `@InjectableInit`.
