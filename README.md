# `flutter_core` — SRP-Strict Multi-Module Flutter/Dart Core Monorepo

A domain-agnostic, Flutter-idiomatic multi-module foundation managed as a **Dart 3.11+ Pub Workspace + Melos 7.x** monorepo with **`get_it` (`^9.2.1`) + `injectable` microPackages**.

Every module owns **one single responsibility**, follows **one public type per file** (enforced in [AGENTS.md](AGENTS.md)), and all 5 core layers (`core_utilities`, `core_domain`, `core_crypto`, `core_networking`, `core_data`) are **100% Pure Dart** (zero Flutter SDK dependency, sub-second `dart test`, usable across Mobile, Web, Desktop, and CLI/Server).

---

## Module Dependency Graph

```mermaid
flowchart TD
    APP["Consuming Flutter App"]

    APP --> PRES["core_presentation (Flutter)"]
    APP --> DATA["core_data (Pure Dart)"]
    APP --> DOM["core_domain (Pure Dart)"]
    APP --> NET["core_networking (Pure Dart)"]
    APP --> PERS["core_persistence (Flutter)"]
    APP --> DEV["core_device (Flutter)"]
    APP --> BIO["core_biometric (Flutter — Optional)"]
    APP --> CRYPTO["core_crypto (Pure Dart — Optional)"]
    APP --> UTIL["core_utilities (Pure Dart)"]

    PRES --> DOM
    DATA --> DOM
    DATA --> NET
    DATA --> UTIL
    NET --> UTIL
    PERS --> UTIL
    DEV --> UTIL
    CRYPTO --> UTIL
```

---

## Packages

| Package | Runtime | Single Responsibility |
| --- | --- | --- |
| [`core_utilities`](packages/core_utilities/README.md) | **Pure Dart** | `Clock`, `SecureRandomProvider`, `ConnectivityMonitor` & `ConnectionStatus` contract, `BaseMapper`, safe Dart extensions, and `testing.dart` (`FakeClock`, `FakeConnectivityMonitor`) |
| [`core_domain`](packages/core_domain/README.md) | **Pure Dart** | Innermost Clean Architecture domain contracts with ZERO networking dependency: `CoreResult` (`CoreSuccess`, `CoreError`), open/extensible `CoreFailure` hierarchy, and `CoreUseCase` family |
| [`core_data`](packages/core_data/README.md) | **Pure Dart** | Data-layer orchestration bridging `core_networking` and `core_domain`: `BaseRepository` (`executeRemote`, `executeLocal`, `executeOfflineFirst`, `executeSafe`) and pluggable `NetworkErrorToFailureMapper` |
| [`core_networking`](packages/core_networking/README.md) | **Pure Dart** | Transport networking: `NetworkConfig`, `SslConfiguration`, `RetryConfig`, `DioFactory` (`dio_cache_interceptor`, `dio_smart_retry`, `pretty_dio_logger`), `SafeApiCaller`, `HeadersInterceptor`, `ConnectivityInterceptor`, unified `RestResult`, HTTP-standard `NetworkError`, pluggable `ErrorResponseParser` |
| [`core_crypto`](packages/core_crypto/README.md) | **Pure Dart (Optional)** | Library-agnostic cryptography: `CryptoManager`, AES-GCM/CBC-HMAC, async RSA-OAEP, SHA-256/512, HMAC signing, ECDH P-256 key agreement, JWS HS256, `CryptoEncoder`, `ConstantTimeEquals` |
| [`core_persistence`](packages/core_persistence/README.md) | **Flutter** | Typed local key-value persistence (`CachingManager`) backed by `SharedPreferencesAsync`, `FlutterSecureStorage`, and in-memory store, with collision-safe TTL envelopes and key namespacing |
| [`core_biometric`](packages/core_biometric/README.md) | **Flutter (Optional)** | Library-agnostic platform biometric authentication (`BiometricProvider` via `local_auth`) with normalized `BiometricCapabilityType` and localized prompt support |
| [`core_device`](packages/core_device/README.md) | **Flutter** | OS/Hardware bindings: `DeviceInfoProvider` (`device_info_plus` + `package_info_plus`) and `ConnectivityMonitorImpl` (`connectivity_plus` + `internet_connection_checker_plus`) |
| [`core_presentation`](packages/core_presentation/README.md) | **Flutter** | MVI bloc base classes (`BaseBloc`, `StatefulBlocWidget`, `StatelessBlocWidget`), plus `BlocSideEffectListener`, composable `UiState<T>` typed with `CoreFailure`, and `testing.dart` (`BlocSideEffectCollector`) |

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

## Wiring DI in a Consuming App (`get_it` + `injectable`)

```dart
import 'package:core_biometric/core_biometric.dart';
import 'package:core_crypto/core_crypto.dart';
import 'package:core_data/core_data.dart';
import 'package:core_device/core_device.dart';
import 'package:core_networking/core_networking.dart';
import 'package:core_persistence/core_persistence.dart';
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
    ExternalModule(CoreDataPackageModule),
    ExternalModule(CorePersistencePackageModule),
    ExternalModule(CoreBiometricPackageModule),
    ExternalModule(CoreDevicePackageModule),
  ],
)
Future<void> configureDependencies() async => sl.init();
```

Then run `dart run build_runner build --delete-conflicting-outputs` in your app and call `await configureDependencies();` before `runApp(...)`.
