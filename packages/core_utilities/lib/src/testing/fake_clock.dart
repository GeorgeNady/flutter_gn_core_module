import '../clock/clock.dart';

/// Deterministic [Clock] fake for unit tests.
class FakeClock implements Clock {
  FakeClock({DateTime? initialTime})
      : _current = initialTime ?? DateTime.utc(2026, 1, 1, 12);

  DateTime _current;

  void advance(Duration delta) {
    _current = _current.add(delta);
  }

  void setNow(DateTime dateTime) {
    _current = dateTime;
  }

  @override
  DateTime now() => _current;

  @override
  DateTime nowUtc() => _current.toUtc();

  @override
  int currentEpochMillis() => _current.millisecondsSinceEpoch;
}
