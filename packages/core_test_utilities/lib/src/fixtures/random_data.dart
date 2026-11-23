import 'dart:math';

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
