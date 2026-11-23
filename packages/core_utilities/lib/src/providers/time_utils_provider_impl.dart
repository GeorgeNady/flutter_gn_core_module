import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

import 'time_utils_provider.dart';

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
    if (pattern == null) return DateTime.tryParse(trimmed);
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
