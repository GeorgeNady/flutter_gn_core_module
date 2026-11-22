import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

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
