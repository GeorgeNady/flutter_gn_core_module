# Changelog

## [0.2.0] - 2026-11-23
### Changed
- Converted to **100% Pure Dart** (zero Flutter SDK dependency).
- Consolidated ALL networking concerns into `core_networking`: `NetworkConfig`, `UrlsProvider`, `SslConfiguration`, `CertificateProvider`, `ConnectivityMonitor` contract, `ApiRateLimiter`, `RestResult`, `RestErrorResult`, `CoreResponse`, `ErrorResponse`, `FlexibleMessage`, `NetworkError`, `NetworkException`, `EmptyJsonValueStripper`.
- Removed dependencies on `core_configurations`, `core_persistence`, and `core_screen_name_provider` (now depends ONLY on `core_utilities`).
- Wired IO/Web conditional SSL pinning into `DioFactory` and wired `GlobalErrorSender` into `RefreshInterceptor`.

## [0.1.0] - 2026-11-22
### Added
- Initial release.
