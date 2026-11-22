# `core_networking`

Modern Dio + Retrofit-compatible networking layer with pluggable response/error parsers, queued 401 token refresh, connectivity short-circuiting, and tag-based response caching.

## Key Components

| Component | Purpose |
| --- | --- |
| `DioFactory` | Builds an ordered, configured `Dio` instance from `NetworkConfig` and optional plugins |
| `SafeApiCaller` | Executes Dio/Retrofit calls and maps outcomes into `RestResult<T>` / `RestErrorResult<T, E>` |
| `ResponseParser` / `GeneralBusinessErrorParser` | Pluggable response & error mapping contracts (override for custom API envelopes) |
| `TokenProvider` / `TokenRefresher` / `HeadersProvider` | Pluggable auth & custom header contracts |
| Interceptors | `ConnectivityInterceptor`, `HeadersInterceptor`, `AuthorizationInterceptor`, `RefreshInterceptor` (`QueuedInterceptor`), `EmptyStrippingInterceptor`, `NetworkCacheInterceptor`, `CacheInvalidationInterceptor`, `CoreLoggerInterceptor` |
| `NetworkCachingManager` | TTL + tag-based HTTP response caching |
| `SafeEnumConverter` | Fault-tolerant `JsonConverter` for backend enums |

## DI Registration

Include `ExternalModule(CoreNetworkingPackageModule)` in your app's `@InjectableInit`.
