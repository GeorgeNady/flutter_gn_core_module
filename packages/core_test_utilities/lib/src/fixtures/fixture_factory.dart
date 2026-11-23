import 'random_data.dart';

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
