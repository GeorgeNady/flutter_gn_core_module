extension CoreDateTimeX on DateTime {
  DateTime get startOfDay =>
      isUtc ? DateTime.utc(year, month, day) : DateTime(year, month, day);

  DateTime get endOfDay => isUtc
      ? DateTime.utc(year, month, day, 23, 59, 59, 999, 999)
      : DateTime(year, month, day, 23, 59, 59, 999, 999);

  bool isSameCalendarDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
