# `flutter_core` Architecture & Coding Rules

All contributors and AI agents working inside `flutter_core` MUST follow these rules without exception.

## 1. One Public Type Per File (Strict)

- **Every public `class`, `enum`, `mixin`, or `extension` MUST live in its own dedicated file.**
- Never place multiple public classes, interfaces, implementations, or enums inside a single `.dart` file.
- **File naming**: The filename MUST be the `snake_case` equivalent of the public type it defines:
  - `BaseBloc` → `base_bloc.dart`
  - `BiometricProvider` → `biometric_provider.dart`
  - `BiometricProviderImpl` → `biometric_provider_impl.dart`
  - `RefreshInterceptor` → `refresh_interceptor.dart`
- **Interfaces and implementations**: Always separate `<Name>` (`foo.dart`) from `<Name>Impl` (`foo_impl.dart`).
- **Sealed hierarchies**: Because Dart requires subclasses of a `sealed class` to reside in the same library, declare the sealed root in `<base>.dart` and place each subtype in its own separate file using `part` / `part of` (e.g., `core_result.dart` with `part 'core_success.dart';`, `part 'core_failure.dart';`, etc.).
- **Private helper classes**: A private `_FooState` or private internal entry class (`_CachedEntry`) may reside alongside the single public class that owns it.

## 2. Package Organization & Single Responsibility Principle (SRP)

- Every package under `packages/` owns **exactly one architectural responsibility**:
  - **Pure Dart (ZERO Flutter SDK dependency)**:
    - `core_utilities` — Cross-cutting helpers (clock, randomization, formatting, locale, runtime config, global error bus, extensions).
    - `core_crypto` — Symmetric/asymmetric cryptography, hashing, HMAC signing, key agreement, JWS, encoding.
    - `core_networking` — ALL networking concerns (HTTP config, SSL pinning, `DioFactory`, `SafeApiCaller`, interceptors, parsers, `RestResult`, `NetworkError`, `ConnectivityMonitor` contract, `ApiRateLimiter`, response caching).
    - `core_domain` — Clean Architecture domain foundations (`BaseRepository`, `CoreUseCase` family, `CoreResult`/`CoreFailure`, mappers, pagination models, `SyncState`).
  - **Flutter Packages**:
    - `core_persistence` — Local key-value caching (`CachingManager`, `CacheKey`, `CacheEntry`).
    - `core_biometric` — Platform biometric auth (`BiometricProvider`) & ephemeral biometric session holder.
    - `core_device` — OS/hardware plugin bindings (`DeviceInfoProvider`, `ConnectivityMonitorImpl`).
    - `core_presentation` — UI state management (`state_management/bloc/` + `state_management/bloc_widgets/`), screen tracking, session timeout lifecycle, deep links, UI events.
    - `core_test_utilities` — Dev-only fixtures, stream/BLoC test observers, and fakes.
- **No business logic**: Never add domain-specific constants, endpoints, screen names, or entity rules to `flutter_core`. Use interfaces and extension points (Open/Closed + Dependency Inversion).
- **No circular dependencies**: Respect the layered dependency graph documented in `README.md`.

## 3. Presentation State Management Layout

Inside `packages/core_presentation/lib/src/state_management/`:
- `bloc/` contains BLoC abstractions (`base_bloc.dart`, `base_event.dart`, `base_side_effect.dart`, `base_state.dart`).
- `bloc_widgets/` contains widget bindings (`stateless_bloc_widget.dart`, `stateful_bloc_widget.dart`, `stateful_bloc_widget_state.dart`, `bloc_side_effect_listener.dart`).

## 4. Dependency Injection & Verification

- Every runtime package with concrete singletons registers them via `get_it` + `injectable` (`@InjectableInit.microPackage()`).
- Always export all public files through the package's single root barrel file (`lib/<package_name>.dart`).
- After adding or moving DI-annotated classes, run:
  ```bash
  melos run build_runner --no-select
  melos run analyze --no-select
  melos run test --no-select
  ```
