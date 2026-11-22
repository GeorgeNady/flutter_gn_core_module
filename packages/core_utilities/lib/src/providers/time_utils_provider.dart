import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

/// Common date/time formatting patterns.
enum DateTimeFormatPattern {
  iso8601("yyyy-MM-dd'T'HH:mm:ss"),
  dateOnly('yyyy-MM-dd'),
  displayDate('dd MMM yyyy'),
  displayDateTime('dd MMM yyyy, HH:mm'),
  time24('HH:mm'),
  time12('hh:mm a');

  const DateTimeFormatPattern(this.pattern);
  final String pattern;
}

/// Injectable clock and date/time formatting provider (makes time-dependent code deterministic in tests).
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

@LazySingleton(as: TimeUtilsProvider)
class TimeUtilsProviderImpl implements TimeUtilsProvider {
  const TimeUtilsProviderImpl();

  @override
  DateTime now() => DateTime.now();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  int currentEpochMillis() => DateTime.now().millisecondsSinceEpoch;

  @override
  String format(
    DateTime dateTime, {
    String pattern = 'yyyy-MM-dd',
    String? locale,
  }) =>
      DateFormat(pattern, locale).format(dateTime);

  @override
  DateTime? parse(
    String input, {
    String? pattern,
    String? locale,
    bool utc = false,
  }) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;
    if (pattern == null) {
      return DateTime.tryParse(trimmed);
    }
    try {
      return DateFormat(pattern, locale).parse(trimmed, utc);
    } on FormatException {
      return null;
    }
  }

  @override
  bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
