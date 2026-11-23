# `core_networking` (Pure Dart)

Self-contained, single-responsibility **Pure Dart** networking module owning all HTTP, transport result, SSL pinning, connectivity contract, rate limiting, and response caching concerns.

## Key Components
- **Config & SSL**: `NetworkConfig`, `UrlsProvider`, `CertificateProvider`, `SslConfiguration` (wired into `DioFactory` via conditional IO/Web adapter)
- **Transport Results & Models**: `RestResult<T>`, `RestErrorResult<T, E>`, `CoreResponse<T>`, `ErrorResponse`, `FlexibleMessage`, `NetworkError`, `NetworkException`, `EmptyJsonValueStripper`
- **Connectivity & Throttling**: `ConnectivityMonitor` contract (implemented by `core_device`), `ApiRateLimiter`
- **Client & Execution**: `DioFactory`, `SafeApiCaller`, pluggable `ResponseParser`, `GeneralBusinessErrorParser`, `TokenProvider`, `TokenRefresher`, `HeadersProvider`, `SafeEnumConverter`
- **Interceptors**: `ConnectivityInterceptor`, `HeadersInterceptor`, `AuthorizationInterceptor`, `RefreshInterceptor` (wired with optional `GlobalErrorSender`), `EmptyStrippingInterceptor`, `NetworkCacheInterceptor`, `CacheInvalidationInterceptor`, `CoreLoggerInterceptor`
- **Caching**: Self-contained `NetworkCachingManager` with TTL & tag invalidation

## DI Registration
Include `ExternalModule(CoreNetworkingPackageModule)` in your app's `@InjectableInit`.
