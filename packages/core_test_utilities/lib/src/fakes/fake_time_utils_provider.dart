import 'package:core_utilities/core_utilities.dart';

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
