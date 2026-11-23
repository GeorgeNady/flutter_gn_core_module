extension CoreStringX on String {
  bool get isBlank => trim().isEmpty;

  bool get isNotBlank => !isBlank;

  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String? get nullIfBlank => isBlank ? null : this;

  String mask({
    int visibleStart = 2,
    int visibleEnd = 2,
    String maskChar = '*',
  }) {
    if (length <= visibleStart + visibleEnd) return this;
    final maskedLen = length - visibleStart - visibleEnd;
    return '${substring(0, visibleStart)}'
        '${maskChar * maskedLen}'
        '${substring(length - visibleEnd)}';
  }
}
