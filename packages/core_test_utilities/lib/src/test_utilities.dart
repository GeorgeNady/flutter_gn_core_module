import 'dart:async';
import 'dart:math';

import 'package:core_crypto/core_crypto.dart';
import 'package:core_networking/core_networking.dart';
import 'package:core_persistence/core_persistence.dart';
import 'package:core_presentation/core_presentation.dart';
import 'package:core_utilities/core_utilities.dart';

/// Deterministic or random primitive generator for test fixtures.
class RandomData {
  RandomData({int? seed}) : _random = Random(seed);

  final Random _random;

  static const _chars =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  int nextInt({int min = 0, int max = 10000}) =>
      min + _random.nextInt(max - min);

  double nextDouble({double min = 0, double max = 1000}) =>
      min + _random.nextDouble() * (max - min);

  bool nextBool() => _random.nextBool();

  String nextString({int length = 12}) => List<String>.generate(
        length,
        (_) => _chars[_random.nextInt(_chars.length)],
      ).join();

  String nextEmail() => '${nextString(length: 8).toLowerCase()}@example.test';

  DateTime nextDateTime({DateTime? start, DateTime? end}) {
    final from = (start ?? DateTime.utc(2020)).millisecondsSinceEpoch;
    final to = (end ?? DateTime.utc(2030)).millisecondsSinceEpoch;
    final span = (to - from).clamp(1, 1 << 31);
    return DateTime.fromMillisecondsSinceEpoch(
      from + _random.nextInt(span),
      isUtc: true,
    );
  }
}

/// Registry-based test fixture builder.
class FixtureFactory {
  FixtureFactory({RandomData? random}) : random = random ?? RandomData();

  final RandomData random;
  final Map<Type, Object Function(FixtureFactory factory)> _builders =
      <Type, Object Function(FixtureFactory factory)>{};

  void register<T extends Object>(T Function(FixtureFactory factory) builder) {
    _builders[T] = builder;
  }

  T create<T extends Object>() {
    final builder = _builders[T];
    if (builder != null) return builder(this) as T;
    if (T == String) return random.nextString() as T;
    if (T == int) return random.nextInt() as T;
    if (T == double) return random.nextDouble() as T;
    if (T == bool) return random.nextBool() as T;
    if (T == DateTime) return random.nextDateTime() as T;

    throw StateError(
      'No fixture builder registered for type $T. '
      'Call fixtureFactory.register<$T>(...) first.',
    );
  }

  List<T> createList<T extends Object>({int count = 3}) =>
      List<T>.generate(count, (_) => create<T>());
}

/// Records all values, errors, and completion state emitted by a [Stream].
class TestStreamObserver<T> {
  TestStreamObserver(Stream<T> stream) {
    _subscription = stream.listen(
      _values.add,
      onError: _errors.add,
      onDone: () => _isDone = true,
    );
  }

  late final StreamSubscription<T> _subscription;
  final List<T> _values = <T>[];
  final List<Object> _errors = <Object>[];
  bool _isDone = false;

  List<T> get values => List<T>.unmodifiable(_values);
  List<Object> get errors => List<Object>.unmodifiable(_errors);
  bool get isDone => _isDone;

  Future<void> dispose() => _subscription.cancel();
}

/// Captures one-shot [BaseBloc.sideEffects] during BLoC tests.
class BlocSideEffectCollector<SE extends BaseSideEffect> {
  BlocSideEffectCollector(BaseBloc<BaseEvent, SE, BaseState> bloc) {
    _subscription = bloc.sideEffects.listen(_effects.add);
  }

  late final StreamSubscription<SE> _subscription;
  final List<SE> _effects = <SE>[];

  List<SE> get effects => List<SE>.unmodifiable(_effects);

  Future<void> dispose() => _subscription.cancel();
}

/// Controllable clock for testing TTLs, rate limiters, and session timeouts.
class FakeTimeUtilsProvider extends TimeUtilsProviderImpl {
  FakeTimeUtilsProvider({DateTime? initialTime})
      : _currentTime = initialTime ?? DateTime.utc(2026, 1, 1, 12);

  DateTime _currentTime;

  void advance(Duration delta) {
    _currentTime = _currentTime.add(delta);
  }

  void setNow(DateTime dateTime) {
    _currentTime = dateTime;
  }

  @override
  DateTime now() => _currentTime;

  @override
  DateTime nowUtc() => _currentTime.toUtc();

  @override
  int currentEpochMillis() => _currentTime.millisecondsSinceEpoch;
}

/// Controllable in-memory [ConnectivityMonitor] fake.
class FakeConnectivityMonitor implements ConnectivityMonitor {
  FakeConnectivityMonitor({
    ConnectionStatus initialStatus = ConnectionStatus.wifi,
  }) : _status = initialStatus;

  ConnectionStatus _status;
  final StreamController<ConnectionStatus> _controller =
      StreamController<ConnectionStatus>.broadcast();

  void setStatus(ConnectionStatus status) {
    _status = status;
    if (!_controller.isClosed) _controller.add(status);
  }

  @override
  Future<ConnectionStatus> getCurrentStatus() async => _status;

  @override
  Future<bool> get isConnected async => _status.isConnected;

  @override
  Stream<ConnectionStatus> get onStatusChanged => _controller.stream;

  Future<void> dispose() => _controller.close();
}

/// In-memory [ScreenNameProvider] fake.
class FakeScreenNameProvider extends ScreenNameProviderImpl {}

/// Controllable in-memory [CachingManager] fake.
class FakeCachingManager extends InMemoryCachingManagerImpl {
  FakeCachingManager({FakeTimeUtilsProvider? clock})
      : super(clock ?? FakeTimeUtilsProvider());
}

/// In-memory [KeystoreManager] fake for crypto tests.
class FakeKeystoreManager implements KeystoreManager {
  final Map<String, String> _keys = <String, String>{};

  @override
  Future<bool> containsKey(String alias) async => _keys.containsKey(alias);

  @override
  Future<void> deleteAll() async => _keys.clear();

  @override
  Future<void> deleteKey(String alias) async => _keys.remove(alias);

  @override
  Future<String?> getKey(String alias) async => _keys[alias];

  @override
  Future<void> saveKey(String alias, String encodedKey) async =>
      _keys[alias] = encodedKey;
}
