# `flutter_core` — SRP-Strict Multi-Module Flutter/Dart Core Monorepo

A domain-agnostic, Flutter-idiomatic multi-module foundation managed as a **Dart 3.11+ Pub Workspace + Melos 7.x** monorepo with **`get_it` + `injectable` microPackages**.

Every module owns **one single responsibility**, follows **one public type per file** (enforced in [AGENTS.md](AGENTS.md)), and the 4 core layers (`core_utilities`, `core_crypto`, `core_networking`, `core_domain`) are **100% Pure Dart** (zero Flutter SDK dependency, sub-second `dart test`, usable across Mobile, Web, Desktop, and CLI/Server).

---

## Module Dependency Graph

```mermaid
flowchart TD
    APP["Consuming Flutter App"]

    APP --> PRES["core_presentation (Flutter)"]
    APP --> DOM["core_domain (Pure Dart)"]
    APP --> NET["core_networking (Pure Dart)"]
    APP --> PERS["core_persistence (Flutter)"]
    APP --> BIO["core_biometric (Flutter)"]
    APP --> CRYPTO["core_crypto (Pure Dart)"]
    APP --> DEV["core_device (Flutter)"]
    APP --> UTIL["core_utilities (Pure Dart)"]
    APP -. "dev_dependency" .-> TEST["core_test_utilities"]

    PRES --> DOM
    PRES --> UTIL

    DOM --> NET

    NET --> UTIL
    PERS --> UTIL
    CRYPTO --> UTIL
    DEV --> NET

    TEST --> DOM
    TEST --> NET
    TEST --> PERS
    TEST --> PRES
    TEST --> CRYPTO
    TEST --> BIO
    TEST --> DEV
    TEST --> UTIL
```

---

## Packages

| Package | Runtime | Single Responsibility |
| --- | --- | --- |
| [`core_utilities`](packages/core_utilities/README.md) | **Pure Dart** | Clock/time, secure randomization, number formatting, `LocaleManager` & `Language`, `EnvironmentType`, `ConfigurationManager`, `GlobalErrorBus`, Dart extensions |
| [`core_crypto`](packages/core_crypto/README.md) | **Pure Dart** | `CryptoManager`, AES-GCM/CBC, non-blocking RSA-OAEP (`Isolate.run`), SHA-256/512, HMAC `SignatureProvider`, X25519 key agreement, JWS HS256 & `JwtConfig`, `Encoder`, `KeystoreManager` interface |
| [`core_networking`](packages/core_networking/README.md) | **Pure Dart** | ALL networking in one module: `NetworkConfig`, `UrlsProvider`, wired IO/Web `SslConfiguration`, `ConnectivityMonitor` contract, `ApiRateLimiter`, `RestResult`, `RestErrorResult`, `CoreResponse`, `ErrorResponse`, `NetworkError`, `EmptyJsonValueStripper`, `DioFactory`, `SafeApiCaller`, interceptors, self-contained `NetworkCachingManager`, `SafeEnumConverter` |
| [`core_domain`](packages/core_domain/README.md) | **Pure Dart** | ALL Clean Architecture domain foundations: lean `BaseRepository`, `CoreUseCase` family (`CoreUseCase`, `CoreFlowUseCase`, `CoreResultUseCase`, `CoreResultErrorUseCase`, `CoreOfflineFirstFlowUseCase`), unified `CoreResult`/`CoreFailure`, mappers, BLoC-ready `PagingState`/`PaginatedResult`, `SyncState` |
| [`core_persistence`](packages/core_persistence/README.md) | **Flutter** | Local key-value caching ONLY: `CachingManager` (`SecureCachingManagerImpl`, `StandardCachingManagerImpl`, `InMemoryCachingManagerImpl`), `CacheKey`, `CacheEntry` (TTL) |
| [`core_biometric`](packages/core_biometric/README.md) | **Flutter** | Platform biometric auth (`BiometricProvider` via `local_auth`) + ephemeral `BiometricSessionHolder` |
| [`core_device`](packages/core_device/README.md) | **Flutter** | OS/Hardware bindings: `DeviceInfoProvider` (`device_info_plus` + `package_info_plus`) and `ConnectivityMonitorImpl` (`connectivity_plus`) |
| [`core_presentation`](packages/core_presentation/README.md) | **Flutter** | `BaseBloc` (State + SideEffect), `StatelessBlocWidget`, `StatefulBlocWidget`, `BlocSideEffectListener`, `GeneralUIEvent`, `UiMode`, `ScreenNameProvider` + `RouteScreenNameObserver`, `ActiveSessionManager` + `SessionTimeoutScope`, `DeepLinkManager` |
| [`core_test_utilities`](packages/core_test_utilities/README.md) | **Flutter (dev)** | `FixtureFactory`, `RandomData`, `TestStreamObserver`, `BlocSideEffectCollector`, and reusable fakes (`FakeTimeUtilsProvider`, `FakeConnectivityMonitor`, `FakeScreenNameProvider`, `FakeCachingManager`, `FakeKeystoreManager`) |

---

## Getting Started (Contributing to `flutter_core`)

### 1. Prerequisites
- **Flutter SDK**: `>= 3.24.0`
- **Dart SDK**: `^3.11.0`
- **Melos CLI** (`^7.0.0`):
  ```bash
  dart pub global activate melos
  export PATH="$PATH:$HOME/.pub-cache/bin"
  ```

### 2. Clone & Bootstrap Workspace
```bash
git clone <your-flutter_core-repo-url>
cd flutter_core
flutter pub get
```

### 3. Generate DI MicroPackages (`build_runner`)
Whenever you add or modify `@injectable`, `@lazySingleton`, or `@module` annotations:
```bash
melos run build_runner --no-select
```
> **Note:** Generated `*.module.dart` files are committed to Git so consuming apps work immediately without running `build_runner` inside external dependencies.

### 4. Analyze, Format & Test
```bash
# Strict static analysis across all 9 packages (--fatal-infos)
melos run analyze --no-select

# Run all pure-Dart AND Flutter tests
melos run test --no-select

# Or separately:
melos run test:dart --no-select
melos run test:flutter --no-select

# Format all Dart files
melos run format --no-select
```

---

## Consuming `flutter_core` in Another Flutter App

### Option A: Local Path Dependency
```yaml
dependencies:
  core_utilities:
    path: ../flutter_core/packages/core_utilities
  core_networking:
    path: ../flutter_core/packages/core_networking
  core_domain:
    path: ../flutter_core/packages/core_domain
  core_presentation:
    path: ../flutter_core/packages/core_presentation
  core_persistence:
    path: ../flutter_core/packages/core_persistence
  core_device:
    path: ../flutter_core/packages/core_device
  # Optional security modules:
  core_crypto:
    path: ../flutter_core/packages/core_crypto
  core_biometric:
    path: ../flutter_core/packages/core_biometric

dev_dependencies:
  core_test_utilities:
    path: ../flutter_core/packages/core_test_utilities
```

### Option B: Git Dependency
```yaml
dependencies:
  core_utilities:
    git:
      url: https://github.com/<org>/flutter_core.git
      path: packages/core_utilities
      ref: develop
  core_networking:
    git:
      url: https://github.com/<org>/flutter_core.git
      path: packages/core_networking
      ref: develop
  core_domain:
    git:
      url: https://github.com/<org>/flutter_core.git
      path: packages/core_domain
      ref: develop
  core_presentation:
    git:
      url: https://github.com/<org>/flutter_core.git
      path: packages/core_presentation
      ref: develop
```

### Option C: Git Submodule (Pinned Commit Inside Your App Repo)
1. **Add the submodule** inside your consuming Flutter app:
   ```bash
   git submodule add -b develop https://github.com/<org>/flutter_core.git submodules/flutter_core
   git submodule update --init --recursive
   ```
2. **Reference packages** via relative `path:` in your app's `pubspec.yaml`:
   ```yaml
   dependencies:
     core_utilities:
       path: submodules/flutter_core/packages/core_utilities
     core_networking:
       path: submodules/flutter_core/packages/core_networking
     core_domain:
       path: submodules/flutter_core/packages/core_domain
     core_presentation:
       path: submodules/flutter_core/packages/core_presentation
     core_persistence:
       path: submodules/flutter_core/packages/core_persistence
     core_device:
       path: submodules/flutter_core/packages/core_device

   dev_dependencies:
     core_test_utilities:
       path: submodules/flutter_core/packages/core_test_utilities
   ```
3. **Clone on another machine / CI**:
   ```bash
   git clone --recurse-submodules <your-app-repo-url>
   # Or, if already cloned:
   git submodule update --init --recursive
   ```
4. **Update `flutter_core` to the latest commit**:
   ```bash
   git submodule update --remote --merge submodules/flutter_core
   git add submodules/flutter_core
   git commit -m "chore: bump flutter_core submodule"
   flutter pub get
   ```

---

## Wiring DI in a Consuming App (`get_it` + `injectable`)

```dart
import 'package:core_biometric/core_biometric.dart';
import 'package:core_crypto/core_crypto.dart';
import 'package:core_device/core_device.dart';
import 'package:core_networking/core_networking.dart';
import 'package:core_persistence/core_persistence.dart';
import 'package:core_presentation/core_presentation.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final sl = GetIt.instance;

@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(CoreUtilitiesPackageModule),
    ExternalModule(CoreCryptoPackageModule),
    ExternalModule(CoreNetworkingPackageModule),
    ExternalModule(CorePersistencePackageModule),
    ExternalModule(CoreBiometricPackageModule),
    ExternalModule(CoreDevicePackageModule),
    ExternalModule(CorePresentationPackageModule),
  ],
)
Future<void> configureDependencies() async => sl.init();
```

Then run `dart run build_runner build --delete-conflicting-outputs` in your app and call `await configureDependencies();` before `runApp(...)`.
