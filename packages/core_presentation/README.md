# `core_presentation`

Single-responsibility Flutter presentation package: BLoC architecture, screen tracking, Flutter lifecycle session timeouts, UI events, and deep link resolution.

## Key Components
- `BaseBloc<E, SE, S>` — BLoC base with reactive state and one-shot `sideEffects` broadcast stream
- `StatelessBlocWidget`, `StatefulBlocWidget`, `BlocSideEffectListener` — Ergonomic Flutter widget bindings
- `ScreenNameProvider` & `RouteScreenNameObserver` — Active route tracking for analytics, logging, and headers
- `ActiveSessionManager` & `SessionTimeoutScope` — Automatic Flutter `AppLifecycleListener` + pointer-activity session timeout tracking
- `DeepLinkManager`, `DeepLinkMatcher`, `DeepLinkRoute` — Router-agnostic deep link resolution & post-login pending link buffer
- `GeneralUIEvent`, `GeneralUIEventHandler`, `UiMode`

## DI Registration
Include `ExternalModule(CorePresentationPackageModule)` in your app's `@InjectableInit`.
