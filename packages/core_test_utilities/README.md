# `core_test_utilities`

Dev-only testing toolkit shared across `flutter_core` packages and consuming applications.

## Key Components

| Component | Responsibility |
| --- | --- |
| `FixtureFactory` & `RandomData` | Deterministic/seeded test data & domain model builder |
| `TestStreamObserver<T>` | Records values, errors, and completion from any `Stream` |
| `BlocSideEffectCollector<SE>` | Captures one-shot `BaseBloc.sideEffects` during unit/BLoC tests |
| Core Fakes | `FakeTimeUtilsProvider`, `FakeConnectivityMonitor`, `FakeScreenNameProvider`, `FakeCachingManager`, `FakeKeystoreManager` |

## Usage Examples

### 1. Deterministic Fixtures (`FixtureFactory`)
```dart
import 'package:core_test_utilities/core_test_utilities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fixtures = FixtureFactory(random: RandomData(seed: 100))
    ..register<User>(
      (f) => User(id: f.create<int>(), email: f.random.nextEmail()),
    );

  test('generates reproducible domain fixtures', () {
    final users = fixtures.createList<User>(count: 5);
    expect(users, hasLength(5));
  });
}
```

### 2. Testing `BaseBloc` Side Effects & Streams (`BlocSideEffectCollector` / `TestStreamObserver`)
```dart
test('emits NavigateHome side effect on login success', () async {
  final bloc = LoginBloc(fakeLoginUseCase);
  final collector = BlocSideEffectCollector<LoginSideEffect>(bloc);

  bloc.add(const SubmitLogin('user@test.com', 'secret'));
  await Future<void>.delayed(const Duration(milliseconds: 20));

  expect(collector.effects, [const NavigateHome()]);
  await collector.dispose();
  await bloc.close();
});
```

### 3. Testing TTL Expiration & Offline Behavior with Core Fakes
```dart
test('expires cached entries deterministically with FakeTimeUtilsProvider', () async {
  final clock = FakeTimeUtilsProvider();
  final cache = FakeCachingManager(clock: clock);
  const key = CacheKey('token');

  await cache.set(key, 'abc', ttl: const Duration(minutes: 5));
  expect(await cache.get(key), 'abc');

  clock.advance(const Duration(minutes: 6));
  expect(await cache.get(key), isNull);
});

test('simulates offline/online transitions with FakeConnectivityMonitor', () async {
  final connectivity = FakeConnectivityMonitor(initialStatus: ConnectionStatus.wifi);
  final observer = TestStreamObserver<ConnectionStatus>(connectivity.onStatusChanged);

  connectivity.setStatus(ConnectionStatus.none);
  await Future<void>.delayed(Duration.zero);

  expect(observer.values, [ConnectionStatus.none]);
  await observer.dispose();
  await connectivity.dispose();
});
```
