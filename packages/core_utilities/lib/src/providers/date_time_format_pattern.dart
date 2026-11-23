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
