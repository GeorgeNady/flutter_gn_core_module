/// Injectable clock and date/time formatter (enables deterministic tests).
abstract interface class TimeUtilsProvider {
  DateTime now();

  DateTime nowUtc();

  int currentEpochMillis();

  String format(
    DateTime dateTime, {
    String pattern = 'yyyy-MM-dd',
    String? locale,
  });

  DateTime? parse(
    String input, {
    String? pattern,
    String? locale,
    bool utc = false,
  });

  bool isSameDay(DateTime a, DateTime b);
}
