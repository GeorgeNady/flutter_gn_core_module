import 'dart:typed_data';

/// General-purpose string extensions.
extension CoreStringX on String {
  bool get isBlank => trim().isEmpty;

  bool get isNotBlank => !isBlank;

  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String? get nullIfBlank => isBlank ? null : this;

  String mask({int visibleStart = 2, int visibleEnd = 2, String maskChar = '*'}) {
    if (length <= visibleStart + visibleEnd) return this;
    final maskedLen = length - visibleStart - visibleEnd;
    return '${substring(0, visibleStart)}'
        '${maskChar * maskedLen}'
        '${substring(length - visibleEnd)}';
  }
}

extension CoreNullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;

  bool get isNotNullOrBlank => !isNullOrBlank;

  String orEmpty() => this ?? '';
}

/// Numeric utility extensions.
extension CoreNumX on num {
  bool isBetween(num min, num max, {bool inclusive = true}) =>
      inclusive ? (this >= min && this <= max) : (this > min && this < max);
}

/// Collection utility extensions.
extension CoreIterableX<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }

  Map<K, List<T>> groupBy<K>(K Function(T element) keySelector) {
    final map = <K, List<T>>{};
    for (final element in this) {
      final key = keySelector(element);
      (map[key] ??= <T>[]).add(element);
    }
    return map;
  }
}

extension CoreListX<T> on List<T> {
  List<List<T>> chunked(int size) {
    assert(size > 0, 'chunk size must be positive');
    final chunks = <List<T>>[];
    for (var i = 0; i < length; i += size) {
      final end = (i + size < length) ? i + size : length;
      chunks.add(sublist(i, end));
    }
    return chunks;
  }
}

/// DateTime utility extensions.
extension CoreDateTimeX on DateTime {
  DateTime get startOfDay => DateTime(year, month, day);

  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  bool isSameCalendarDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}

/// Duration formatting extensions.
extension CoreDurationX on Duration {
  String toMmSs() {
    final totalSeconds = inSeconds.abs();
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return isNegative ? '-$minutes:$seconds' : '$minutes:$seconds';
  }
}

/// Byte array hex encoding/decoding extensions.
extension CoreUint8ListX on Uint8List {
  String toHexString() {
    final buffer = StringBuffer();
    for (final byte in this) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}

extension CoreHexStringX on String {
  Uint8List hexToBytes() {
    final cleaned = replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length.isOdd) {
      throw const FormatException('Hex string must have an even length');
    }
    final bytes = Uint8List(cleaned.length ~/ 2);
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return bytes;
  }
}

/// Safe enum lookup by name.
extension CoreEnumLookupX<T extends Enum> on Iterable<T> {
  T? byNameOrNull(String? name, {bool caseInsensitive = true}) {
    if (name == null) return null;
    final target = caseInsensitive ? name.toLowerCase() : name;
    for (final value in this) {
      final candidate = caseInsensitive ? value.name.toLowerCase() : value.name;
      if (candidate == target) return value;
    }
    return null;
  }
}
