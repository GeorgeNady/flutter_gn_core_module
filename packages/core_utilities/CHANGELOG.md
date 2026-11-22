# Changelog

All notable changes to `core_utilities` will be documented in this file.

## [0.1.0] - 2026-11-22

### Added
- `BaseRepository` with remote/local execution, retries, typed errors, and offline-first streams.
- `RestResult`, `RestErrorResult`, `CoreResponse`, `ErrorResponse`, `FlexibleMessage`, `NetworkError`, `NetworkException`, `EmptyJsonValueStripper`.
- `Result<T>`, `SyncState`, `SelectedItem`, `TimedResult`, `BaseMapper`, `DomainMapper`, `CorePagingSource`.
- `ConnectivityMonitor`, `GlobalErrorBus`, `PushNotificationManager` (interface), `LocaleManager`.
- `TimeUtilsProvider`, `RandomizationProvider`, `JsonMappingProvider`, `NumberFormattingProvider`, `CountDownTimerProvider`, and core Dart extensions.
- `CoreUtilitiesPackageModule` injectable microPackage.
