# `core_presentation`

Domain-agnostic presentation foundation built on `flutter_bloc` (`BaseBloc` with State + SideEffect) and the modern `CoreUseCase` family.

## Key Components

| Component | Purpose |
| --- | --- |
| `BaseBloc<E, SE, S>` | BLoC base class with typed reactive state and one-shot `sideEffects` broadcast stream |
| `StatelessBlocWidget` / `StatefulBlocWidget` / `BlocSideEffectListener` | Ergonomic widget bindings for `BaseBloc` and side-effect subscriptions |
| `CoreResult<T>` | Presentation sealed result (`CoreSuccess` / `CoreFailure` subtypes) |
| `CoreUseCase` family | `CoreUseCase`, `CoreFlowUseCase`, `CoreResultUseCase`, `CoreResultErrorUseCase`, `CoreOfflineFirstFlowUseCase`, `ErrorMapper`, `ResultErrorMapper` |
| `GeneralUIEvent` / `GeneralUIEventHandler` | Cross-cutting UI event abstraction (loading, messages, session expiry, offline) |
| `ActiveSessionManager` | Foreground inactivity & background return timeout tracker |
| `DeepLinkManager` / `DeepLinkMatcher` | Router-agnostic deep link resolver & pending link buffer |
| Platform Contracts | `CoreNavigator`, `ResultNavigator`, `PermissionManager`, `FileManager`, `ShareSheetManager` |

## DI Registration

Include `ExternalModule(CorePresentationPackageModule)` in your app's `@InjectableInit`.
