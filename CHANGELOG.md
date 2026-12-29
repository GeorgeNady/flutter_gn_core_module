# Changelog

All notable changes to the `flutter_core` workspace will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.5.0] - 2026-12-29

### Added
- `core_crypto` 0.4.0: `EncryptedPayload.fromCombinedBytes` factory to parse `iv || cipherText || mac` binary payloads with length validation.

### Changed
- `core_crypto` 0.4.0: generalized `runCpuBound` to accept `FutureOr<T>` and offloaded `AesGcmEncryptionProvider` encrypt/decrypt calls for payloads `>= 64 KB` onto a background isolate.
- `core_persistence` 0.4.0: bound default Apple Keychain accessibility to `KeychainAccessibility.first_unlock_this_device`, normalized Android `flutter_secure_storage` v10 `"Data has been reset"` sentinel to `null`, and widened `flutter_secure_storage` constraint to `>=9.2.4 <11.0.0`.

## [0.4.0] - 2026-12-19

### Changed
- `core_presentation` 0.4.0: vendored `flutter_gn_mvi_bloc_widget` v1.1.0 (dba7c47) into `lib/src/state_management/mvi`. The public exports are unchanged.

### Removed
- Git dependency on `flutter_gn_mvi_bloc_widget`.

## [0.3.0] - 2026-12-15

### Added
- `core_data` 0.1.0 (Pure Dart): `BaseRepository` and `NetworkErrorToFailureMapper`, bridging `core_networking` and `core_domain`.
- `core_domain`: extensible `CoreFailure` hierarchy, one type per failure.
- `core_presentation`: `UiState<T>` and a `testing.dart` entry point with `BlocSideEffectCollector`.
- `core_utilities`: `Clock`, `SecureRandomProvider`, and a `testing.dart` entry point with `FakeClock` and `FakeConnectivityMonitor`.
- `core_networking`: `RetryConfig`, plus `dio_cache_interceptor`, `dio_smart_retry` and `pretty_dio_logger`.

### Changed
- **Breaking:** `core_domain` no longer depends on `core_networking`; `BaseRepository` moved to `core_data`.
- **Breaking:** `ConnectivityMonitor` contract moved from `core_networking` to `core_utilities`, and `BaseMapper` from `core_domain` to `core_utilities`.
- `core_presentation` uses `flutter_gn_mvi_bloc_widget` instead of its own bloc base classes.
- Split source files to one public type per file and upgraded `get_it` to `^9.2.1`.

### Removed
- **Breaking:** `core_test_utilities`, replaced by the `testing.dart` entry points.
- **Breaking:** `core_domain` pagination models and `SyncState`.
- **Breaking:** `core_networking` token contracts, `NetworkCachingManager`, `ApiRateLimiter` and `SafeEnumConverter`.
- **Breaking:** `core_presentation` `ScreenNameProvider`, `ActiveSessionManager`, `DeepLinkManager` and `GeneralUIEvent`.
- **Breaking:** `core_utilities` `ConfigurationManager`, `GlobalErrorBus` and `LocaleManager`.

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
