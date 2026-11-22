# `core_persistence`

Domain-agnostic key-value caching with optional TTL expiration, API rate limiting, and in-memory biometric session storage.

## Key Components

| Component | Purpose |
| --- | --- |
| `CachingManager` | Unified async key-value interface with TTL support |
| `SecureCachingManagerImpl` | Encrypted storage backed by `flutter_secure_storage` (`@Named(CachingQualifiers.secure)`) |
| `StandardCachingManagerImpl` | General storage backed by `shared_preferences` (`@Named(CachingQualifiers.standard)`) |
| `InMemoryCachingManagerImpl` | Fast ephemeral TTL cache (`@Named(CachingQualifiers.inMemory)`) |
| `CacheKey` | Extensible domain-agnostic cache key value object |
| `ApiRateLimiter` | Cooldown-based API call throttling |
| `BiometricSessionHolder` | Ephemeral in-memory biometric session token holder |

## DI Registration

Include `ExternalModule(CorePersistencePackageModule)` in your app's `@InjectableInit`. Inject using `@Named(CachingQualifiers.secure)` or `@Named(CachingQualifiers.standard)`.
