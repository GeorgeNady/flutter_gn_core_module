import 'dart:math';

/// Deterministic or random primitive generator for unit test fixtures.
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

/// Registry-based test fixture builder (Dart equivalent of Kotlin `kotlinFixture`).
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
    if (builder != null) {
      return builder(this) as T;
    }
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
