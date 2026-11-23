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
