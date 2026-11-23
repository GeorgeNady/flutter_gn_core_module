# `core_test_utilities`

Dev-only testing toolkit shared across `flutter_core` packages and consuming apps.

## Key Components
- `FixtureFactory` & `RandomData` — Seeded/random object builder
- `TestStreamObserver<T>` — Records values, errors, and completion from any `Stream`
- `BlocSideEffectCollector<SE>` — Captures one-shot `BaseBloc.sideEffects`
- Core Fakes: `FakeTimeUtilsProvider`, `FakeConnectivityMonitor`, `FakeScreenNameProvider`, `FakeCachingManager`, `FakeKeystoreManager`
