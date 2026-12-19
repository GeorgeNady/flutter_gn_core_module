# `flutter_core` Architecture & Coding Rules

All contributors and AI agents working inside `flutter_core` MUST follow these rules without exception.

## 1. One Public Type Per File (Strict)

- **Every public `class`, `enum`, `mixin`, or `extension` MUST live in its own dedicated file.**
- Never place multiple public classes, interfaces, implementations, or enums inside a single `.dart` file.
- **File naming**: The filename MUST be the `snake_case` equivalent of the public type it defines:
  - `BaseRepository` → `base_repository.dart`
  - `BiometricProvider` → `biometric_provider.dart`
  - `BiometricProviderImpl` → `biometric_provider_impl.dart`
  - `HeadersInterceptor` → `headers_interceptor.dart`
- **Interfaces and implementations**: Always separate `<Name>` (`foo.dart`) from `<Name>Impl` (`foo_impl.dart`).
- **Sealed hierarchies**: Because Dart requires subclasses of a `sealed class` to reside in the same library, declare the sealed root in `<base>.dart` and place each subtype in its own separate file using `part` / `part of` (e.g., `core_result.dart` with `part 'core_success.dart';`, `part 'core_error.dart';`, etc.).
- **Private helper classes**: A private `_FooState` or private internal entry class (`_CachedEntry`) may reside alongside the single public class that owns it.

## 2. Package Organization & Single Responsibility Principle (SRP)

- Every package under `packages/` owns **exactly one architectural responsibility**:
  - **Pure Dart (ZERO Flutter SDK dependency)**:
    - `core_utilities` — Cross-cutting helpers (`Clock`, `SecureRandomProvider`, `ConnectivityMonitor` contract, `BaseMapper`, safe Dart extensions) + optional `testing.dart` fakes (`FakeClock`, `FakeConnectivityMonitor`).
    - `core_domain` — Innermost Clean Architecture domain foundations (`CoreResult`/`CoreSuccess`/`CoreError`, open/extensible `CoreFailure` hierarchy, `CoreUseCase` family) with ZERO networking dependency.
    - `core_crypto` — Optional library-agnostic cryptography (`CryptoManager`, AES-GCM/CBC-HMAC, async RSA-OAEP, SHA-256/512, HMAC signing, ECDH P-256 key agreement, JWS HS256, `CryptoEncoder`, `ConstantTimeEquals`).
    - `core_networking` — ALL transport networking concerns (`NetworkConfig`, `SslConfiguration`, `RetryConfig`, `DioFactory` wired with `dio_cache_interceptor`/`dio_smart_retry`/`pretty_dio_logger`, `SafeApiCaller`, `HeadersInterceptor`, `ConnectivityInterceptor`, unified `RestResult`, HTTP-standard `NetworkError`, pluggable `ErrorResponseParser` & `ResponseParser`).
    - `core_data` — Data-layer orchestration (`BaseRepository`, `NetworkErrorToFailureMapper`) bridging `core_networking` and `core_domain`.
  - **Flutter Packages**:
    - `core_persistence` — Typed local key-value caching (`CachingManager` backed by `SharedPreferencesAsync`, `FlutterSecureStorage`, and in-memory store, with collision-safe TTL envelopes and key namespacing).
    - `core_biometric` — Optional library-agnostic platform biometric auth (`BiometricProvider` via `local_auth`).
    - `core_device` — OS/hardware plugin bindings (`DeviceInfoProvider`, `ConnectivityMonitorImpl` using `connectivity_plus` + `internet_connection_checker_plus`).
    - `core_presentation` — Presentation foundations: the MVI bloc base classes (`src/state_management/mvi`), plus `BlocSideEffectListener`, composable `UiState<T>` typed with `CoreFailure`, and `testing.dart` (`BlocSideEffectCollector`).
- **No business logic**: Never add domain-specific constants, endpoints, auth schemes, screen names, or entity rules to `flutter_core`. Use interfaces and extension points (Open/Closed + Dependency Inversion).
- **No circular dependencies**: Respect the layered dependency graph documented in `README.md`.

## 3. Dependency Injection & Verification

- Every runtime package with concrete singletons registers them via `get_it` + `injectable` (`@InjectableInit.microPackage()`).
- Always export all public files through the package's single root barrel file (`lib/<package_name>.dart`).
- Optional test fakes live in `<package>/lib/testing.dart` rather than a monolithic cross-package test hub.
- After adding or moving DI-annotated classes, run:
  ```bash
  melos run build_runner --no-select
  melos run analyze --no-select
  melos run test --no-select
  ```
