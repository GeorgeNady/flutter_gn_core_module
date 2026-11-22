# `core_test_utilities`

Dev-only testing toolkit shared by `flutter_core` packages and consuming applications.

## Key Components

| Component | Purpose |
| --- | --- |
| `FixtureFactory` / `RandomData` | Registry-based random/seeded test object builder |
| `TestStreamObserver<T>` | Records emitted values, errors, and completion state from any `Stream` |
| `BlocSideEffectCollector<SE>` | Captures one-shot `BaseBloc.sideEffects` during unit/BLoC tests |
| `collectPages` | Sequentially drains pages from a `CorePagingSource` in tests |
| Core Fakes | `FakeTimeUtilsProvider`, `FakeConnectivityMonitor`, `FakeScreenNameProvider`, `FakeCachingManager` |

## Usage

Add `core_test_utilities` under `dev_dependencies` in your package or app `pubspec.yaml`.
