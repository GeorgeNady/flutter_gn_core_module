import 'dart:math';
import 'dart:typed_data';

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

/// Cryptographically secure randomization & UUID v4 provider.
abstract interface class RandomizationProvider {
  int nextInt(int max);

  Uint8List nextBytes(int length);

  String generateUuidV4();

  String generateAlphaNumeric(int length);
}

@LazySingleton(as: RandomizationProvider)
class RandomizationProviderImpl implements RandomizationProvider {
  RandomizationProviderImpl() : _random = Random.secure();

  static const _alphaNum =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  final Random _random;

  @override
  int nextInt(int max) => _random.nextInt(max);

  @override
  Uint8List nextBytes(int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = _random.nextInt(256);
    }
    return bytes;
  }

  @override
  String generateUuidV4() {
    final bytes = nextBytes(16);
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final b = List<String>.generate(16, (i) => hex(bytes[i]));
    return '${b.sublist(0, 4).join()}-'
        '${b.sublist(4, 6).join()}-'
        '${b.sublist(6, 8).join()}-'
        '${b.sublist(8, 10).join()}-'
        '${b.sublist(10, 16).join()}';
  }

  @override
  String generateAlphaNumeric(int length) => List<String>.generate(
        length,
        (_) => _alphaNum[_random.nextInt(_alphaNum.length)],
      ).join();
}

/// Locale-aware number and currency formatting provider.
abstract interface class NumberFormattingProvider {
  String formatDecimal(
    num value, {
    int decimalDigits = 2,
    String? locale,
  });

  String formatCurrency(
    num value, {
    required String symbol,
    int decimalDigits = 2,
    String? locale,
  });

  String formatCompact(num value, {String? locale});

  double? parseNumber(String raw, {String? locale});
}

@LazySingleton(as: NumberFormattingProvider)
class NumberFormattingProviderImpl implements NumberFormattingProvider {
  const NumberFormattingProviderImpl();

  @override
  String formatDecimal(
    num value, {
    int decimalDigits = 2,
    String? locale,
  }) =>
      NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: decimalDigits,
      ).format(value);

  @override
  String formatCurrency(
    num value, {
    required String symbol,
    int decimalDigits = 2,
    String? locale,
  }) =>
      NumberFormat.currency(
        locale: locale,
        symbol: symbol,
        decimalDigits: decimalDigits,
      ).format(value);

  @override
  String formatCompact(num value, {String? locale}) =>
      NumberFormat.compact(locale: locale).format(value);

  @override
  double? parseNumber(String raw, {String? locale}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    try {
      return NumberFormat.decimalPattern(locale).parse(trimmed).toDouble();
    } on FormatException {
      return double.tryParse(trimmed);
    }
  }
}
