# `flutter_core` — Multi-Module Flutter/Dart Core Monorepo

A domain-agnostic, SOLID-first multi-module foundation for Flutter applications, managed as a **Dart 3.11+ Pub Workspace + Melos 7.x** monorepo with **`get_it` + `injectable` microPackages**.

---

## Module Dependency Graph

```mermaid
flowchart TD
    APP["Consuming App (any domain)"]

    APP --> PRES["core_presentation"]
    APP --> NET["core_networking"]
    APP --> BIO["core_biometric"]
    APP --> PERS["core_persistence"]
    APP --> CFG["core_configurations"]
    APP --> CRYPTO["core_crypto"]
    APP --> SCR["core_screen_name_provider"]
    APP --> UTIL["core_utilities"]
    APP -. "dev_dependency" .-> TEST["core_test_utilities"]

    PRES --> UTIL
    PRES --> SCR

    NET --> UTIL
    NET --> CFG
    NET --> PERS
    NET --> SCR

    BIO --> CRYPTO
    BIO --> UTIL

    PERS --> UTIL
    CFG --> UTIL
    CRYPTO --> UTIL

    TEST --> UTIL
    TEST --> PERS
    TEST --> PRES
    TEST --> SCR
```

---

## Packages

| Package | Responsibility |
| --- | --- |
| [`core_utilities`](packages/core_utilities/README.md) | `BaseRepository` (offline-first, retry, typed errors), `RestResult`, `Result`, mappers, pagination, `ConnectivityMonitor`, `GlobalErrorBus`, vendor-agnostic `PushNotificationManager`, providers, extensions |
| [`core_screen_name_provider`](packages/core_screen_name_provider/README.md) | Centralized active screen tracking (`ScreenNameProvider`) + Flutter `RouteScreenNameObserver` |
| [`core_configurations`](packages/core_configurations/README.md) | `EnvironmentType`, `ConfigurationManager`, `NetworkConfig`, `DeviceInfoProvider`, `SslConfiguration`, `SignatureProvider` (HMAC-SHA256), `JwtConfig`, `UrlsProvider` |
| [`core_crypto`](packages/core_crypto/README.md) | `CryptoManager`, AES-GCM/CBC, RSA-OAEP, SHA-256/512, HMAC, ECDH X25519, JWS HS256, `KeystoreManager`, `EncryptedTimestampGenerator`, `Encoder` |
| [`core_biometric`](packages/core_biometric/README.md) | `BiometricProvider` (`local_auth`) + `BiometricCryptoProvider` (biometric-gated encryption/decryption & typed exceptions) |
| [`core_persistence`](packages/core_persistence/README.md) | `CachingManager` (secure, standard, in-memory) with TTL expiration, extensible `CacheKey`, `ApiRateLimiter`, `BiometricSessionHolder` |
| [`core_networking`](packages/core_networking/README.md) | Dio + Retrofit-compatible layer, `DioFactory`, `SafeApiCaller`, pluggable `ResponseParser` & `GeneralBusinessErrorParser`, `TokenRefresher` + `RefreshInterceptor`, caching & invalidation interceptors |
| [`core_presentation`](packages/core_presentation/README.md) | `BaseBloc` (State + SideEffect), `StatelessBlocWidget`, `StatefulBlocWidget`, `BlocSideEffectListener`, `CoreUseCase` family, `CoreResult`, `ActiveSessionManager`, `DeepLinkManager`, router/platform contracts |
| [`core_test_utilities`](packages/core_test_utilities/README.md) | Dev-only `FixtureFactory`, `RandomData`, `TestStreamObserver`, `BlocSideEffectCollector`, `collectPages`, and reusable core fakes |

---

## Getting Started (Contributing to `flutter_core`)

### 1. Prerequisites
- **Flutter SDK**: `>= 3.24.0` (verified on `3.41.2`)
- **Dart SDK**: `^3.11.0` (native Pub Workspaces support)
- **Melos CLI** (`^7.0.0`):
  ```bash
  dart pub global activate melos
  ```
  Ensure Dart's global pub cache bin directory is on your `PATH`:
  ```bash
  export PATH="$PATH:$HOME/.pub-cache/bin"
  ```

### 2. Clone & Bootstrap Workspace
```bash
git clone <your-flutter_core-repo-url>
cd flutter_core

# Resolve all workspace dependencies
flutter pub get
# (or: melos bootstrap)
```

### 3. Generate DI MicroPackages (`build_runner`)
Whenever you add or modify `@injectable`, `@lazySingleton`, or `@module` annotations inside any package:
```bash
melos run build_runner --no-select
```
> **Note:** Generated `*.module.dart` files are committed to Git intentionally so consuming apps can import `flutter_core` packages without running `build_runner` inside external dependencies.

### 4. Static Analysis, Formatting & Tests
```bash
# Strict static analysis across all 9 packages (--fatal-infos)
melos run analyze --no-select

# Format all Dart files
melos run format --no-select

# Check formatting (CI)
melos run format:check --no-select

# Run all Flutter unit & DI smoke tests
melos run test:flutter --no-select

# Run a single package's tests directly
cd packages/core_networking && flutter test
```

---

## Consuming `flutter_core` in Another Flutter App

### Option A: Local Path Dependency (During Local Development)
Add only the modules your app needs in your app's `pubspec.yaml`:

```yaml
dependencies:
  core_utilities:
    path: ../flutter_core/packages/core_utilities
  core_screen_name_provider:
    path: ../flutter_core/packages/core_screen_name_provider
  core_configurations:
    path: ../flutter_core/packages/core_configurations
  core_persistence:
    path: ../flutter_core/packages/core_persistence
  core_networking:
    path: ../flutter_core/packages/core_networking
  core_presentation:
    path: ../flutter_core/packages/core_presentation
  # Optional security modules:
  core_crypto:
    path: ../flutter_core/packages/core_crypto
  core_biometric:
    path: ../flutter_core/packages/core_biometric

dev_dependencies:
  core_test_utilities:
    path: ../flutter_core/packages/core_test_utilities
```

### Option B: Git Dependency (Recommended for Shared / Multi-Repo Teams)
```yaml
dependencies:
  core_utilities:
    git:
      url: https://github.com/<org>/flutter_core.git
      path: packages/core_utilities
      ref: main # or a release tag like v0.1.0
  core_networking:
    git:
      url: https://github.com/<org>/flutter_core.git
      path: packages/core_networking
      ref: main
  core_presentation:
    git:
      url: https://github.com/<org>/flutter_core.git
      path: packages/core_presentation
      ref: main
```

### Option C: Git Submodule (Pinned Commit Inside Your App Repo)
Use a Git submodule when you want `flutter_core` checked out inside your consuming app repository at a pinned commit and easy to edit alongside the app:

1. **Add the submodule** inside your consuming Flutter app:
   ```bash
   git submodule add -b develop https://github.com/<org>/flutter_core.git submodules/flutter_core
   git submodule update --init --recursive
   ```
2. **Reference the packages** via relative `path:` in your app's `pubspec.yaml`:
   ```yaml
   dependencies:
     core_utilities:
       path: submodules/flutter_core/packages/core_utilities
     core_screen_name_provider:
       path: submodules/flutter_core/packages/core_screen_name_provider
     core_configurations:
       path: submodules/flutter_core/packages/core_configurations
     core_persistence:
       path: submodules/flutter_core/packages/core_persistence
     core_networking:
       path: submodules/flutter_core/packages/core_networking
     core_presentation:
       path: submodules/flutter_core/packages/core_presentation

   dev_dependencies:
     core_test_utilities:
       path: submodules/flutter_core/packages/core_test_utilities
   ```
3. **Cloning the consuming app on another machine / CI**:
   ```bash
   git clone --recurse-submodules <your-app-repo-url>
   # Or, if already cloned:
   git submodule update --init --recursive
   ```
4. **Updating `flutter_core` to the latest commit**:
   ```bash
   git submodule update --remote --merge submodules/flutter_core
   git add submodules/flutter_core
   git commit -m "chore: bump flutter_core submodule"
   flutter pub get
   ```

---

## Wiring DI in a Consuming App (`get_it` + `injectable`)

1. Add `get_it`, `injectable` (in `dependencies`) and `build_runner`, `injectable_generator` (in `dev_dependencies`) to your app.
2. Register the `flutter_core` microPackages you depend on in your app's `injection.dart`:

```dart
import 'package:core_biometric/core_biometric.dart';
import 'package:core_configurations/core_configurations.dart';
import 'package:core_crypto/core_crypto.dart';
import 'package:core_networking/core_networking.dart';
import 'package:core_persistence/core_persistence.dart';
import 'package:core_presentation/core_presentation.dart';
import 'package:core_screen_name_provider/core_screen_name_provider.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

final sl = GetIt.instance;

@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(CoreUtilitiesPackageModule),
    ExternalModule(CoreScreenNameProviderPackageModule),
    ExternalModule(CoreConfigurationsPackageModule),
    ExternalModule(CoreCryptoPackageModule),
    ExternalModule(CorePersistencePackageModule),
    ExternalModule(CoreBiometricPackageModule),
    ExternalModule(CoreNetworkingPackageModule),
    ExternalModule(CorePresentationPackageModule),
  ],
)
Future<void> configureDependencies() async => sl.init();
```

3. Run code generation in your app:
```bash
dart run build_runner build --delete-conflicting-outputs
```

4. Initialize before `runApp()` in `main.dart`:
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const MyApp());
}
```

### Registering Your App's Domain-Specific Plugins (SOLID Extension Points)
- **Networking**: Provide your own `NetworkConfig`, `TokenProvider`, `TokenRefresher`, `HeadersProvider`, or custom `ResponseParser` / `GeneralBusinessErrorParser` in your app's `@module`, then build `Dio` via `sl<DioFactory>().create(...)`.
- **Caching**: Define domain keys as `const CacheKey('my_key', encrypted: true)` and inject `@Named(CachingQualifiers.secure) CachingManager` or `@Named(CachingQualifiers.standard) CachingManager`.
- **Screen Tracking**: Attach `RouteScreenNameObserver(sl<ScreenNameProvider>())` to `MaterialApp.navigatorObservers` or `GoRouter.observers`.
- **Push Notifications / Permissions / Navigation**: Bind your app's implementation of `PushNotificationManager`, `PermissionManager`, `CoreNavigator`, etc. in your app's DI module.
