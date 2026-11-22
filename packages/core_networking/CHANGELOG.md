# Changelog

All notable changes to `core_networking` will be documented in this file.

## [0.1.0] - 2026-11-22

### Added
- `DioFactory` and `SafeApiCaller`.
- Pluggable `ResponseParser`, `GeneralBusinessErrorParser`, `TokenProvider`, `TokenRefresher`, `HeadersProvider`.
- Interceptors: `ConnectivityInterceptor`, `HeadersInterceptor`, `AuthorizationInterceptor`, `RefreshInterceptor`, `EmptyStrippingInterceptor`, `NetworkCacheInterceptor`, `CacheInvalidationInterceptor`, `CoreLoggerInterceptor`.
- `NetworkCachingManager` with TTL and tag invalidation, plus `SafeEnumConverter`.
- `CoreNetworkingPackageModule` injectable microPackage.
