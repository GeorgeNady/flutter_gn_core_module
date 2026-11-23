# Changelog

All notable changes to the `flutter_core` workspace will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-11-23

### Added
- `core_domain` (Pure Dart): dedicated Clean Architecture domain module owning lean `BaseRepository`, the `CoreUseCase` family, unified `CoreResult`/`CoreFailure`, mappers, BLoC-friendly `PaginatedResult`/`PagingState`, and `SyncState`.
- `core_device` (Flutter): dedicated OS/hardware bindings module owning `DeviceInfoProvider` and `ConnectivityMonitorImpl` (`connectivity_plus`).
- `SessionTimeoutScope` widget in `core_presentation` wiring Flutter `AppLifecycleListener` and pointer activity into `ActiveSessionManager`.
- Wired IO/Web conditional SSL pinning adapter (`configureDioSsl`) inside `core_networking`'s `DioFactory`.
- Non-blocking `Isolate.run` RSA key generation in `core_crypto`.

### Changed
- Converted `core_utilities`, `core_crypto`, `core_networking`, and `core_domain` to **100% Pure Dart** packages (zero Flutter SDK coupling, fast `dart test`).
- Consolidated ALL networking concerns (`NetworkConfig`, `SslConfiguration`, `RestResult`, `NetworkError`, `ConnectivityMonitor` contract, `ApiRateLimiter`, `EmptyJsonValueStripper`, self-contained `NetworkCachingManager`, interceptors, parsers) into `core_networking` — reducing its internal dependencies from 4 packages to 1 (`core_utilities`).
- Consolidated `SignatureProvider` (HMAC-SHA256) and `JwtConfig` into `core_crypto` and removed `flutter_secure_storage` coupling.
- Moved `ScreenNameProvider` + `RouteScreenNameObserver` and `UiMode` into `core_presentation`.
- Moved `BiometricSessionHolder` into `core_biometric` and updated `core_persistence` to use modern `FlutterSecureStorage` defaults.

### Removed
- `core_configurations` and `core_screen_name_provider` (responsibilities redistributed cleanly by SRP).
- Software-AES `BiometricCryptoProvider` (not hardware-bound on Flutter), `EncryptedTimestampGenerator`, duplicate `Result<T>`, Jetpack Paging 3 clone, empty unimplemented platform shells, `JsonMappingProvider`, `CountDownTimerProvider`, `SelectedItem`, `TimedResult`.

## [0.1.0] - 2026-11-22

### Added
- Initial Dart 3.11+ Pub Workspace + Melos 7.x multi-module scaffold.
