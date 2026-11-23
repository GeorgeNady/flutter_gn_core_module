# `core_persistence`

Single-responsibility local key-value persistence layer with TTL expiration.

## Key Components

| Component | Qualifier | Backend |
| --- | --- | --- |
| `SecureCachingManagerImpl` | `@Named(CachingQualifiers.secure)` | `FlutterSecureStorage` (modern defaults) |
| `StandardCachingManagerImpl` | `@Named(CachingQualifiers.standard)` | `SharedPreferences` |
| `InMemoryCachingManagerImpl` | `@Named(CachingQualifiers.inMemory)` | Ephemeral in-memory map |
| `CacheKey` & `CacheEntry` | — | Extensible domain-agnostic keys + TTL envelope |

## DI Registration

Include `ExternalModule(CorePersistencePackageModule)` in your app's `@InjectableInit`.

## Usage Examples

### 1. Defining App Cache Keys (Outside Core)
```dart
import 'package:core_persistence/core_persistence.dart';

abstract final class AppCacheKeys {
  static const accessToken = CacheKey('access_token', encrypted: true);
  static const onboardingSeen = CacheKey('onboarding_seen');
  static const cachedCatalog = CacheKey('cached_catalog');
}
```

### 2. Injecting & Using Secure vs. Standard Storage
```dart
import 'package:core_persistence/core_persistence.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class AuthLocalStorage {
  AuthLocalStorage(
    @Named(CachingQualifiers.secure) this._secureCache,
    @Named(CachingQualifiers.standard) this._standardCache,
  );

  final CachingManager _secureCache;
  final CachingManager _standardCache;

  Future<void> saveAccessToken(String token) => _secureCache.set(
        AppCacheKeys.accessToken,
        token,
        ttl: const Duration(hours: 1),
      );

  Future<String?> readAccessToken() =>
      _secureCache.get(AppCacheKeys.accessToken);

  Future<void> markOnboardingCompleted() =>
      _standardCache.set(AppCacheKeys.onboardingSeen, 'true');

  Future<bool> isOnboardingCompleted() async =>
      await _standardCache.getOrDefault(AppCacheKeys.onboardingSeen, 'false') ==
      'true';
}
```
