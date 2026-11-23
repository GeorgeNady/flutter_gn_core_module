/// Recursively strips empty strings (and optionally nulls/empty collections) from JSON payloads.
class EmptyJsonValueStripper {
  const EmptyJsonValueStripper({
    this.stripNulls = false,
    this.stripEmptyStrings = true,
    this.stripWhitespaceOnlyStrings = false,
    this.stripEmptyCollections = false,
  });

  final bool stripNulls;
  final bool stripEmptyStrings;
  final bool stripWhitespaceOnlyStrings;
  final bool stripEmptyCollections;

  Object? strip(Object? value) {
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((rawKey, rawVal) {
        final cleaned = strip(rawVal);
        if (!_shouldDrop(cleaned)) {
          result[rawKey.toString()] = cleaned;
        }
      });
      return result;
    }
    if (value is List) {
      final result = <dynamic>[];
      for (final item in value) {
        final cleaned = strip(item);
        if (!_shouldDrop(cleaned)) {
          result.add(cleaned);
        }
      }
      return result;
    }
    return value;
  }

  bool _shouldDrop(Object? value) {
    if (value == null) return stripNulls;
    if (value is String) {
      if (stripWhitespaceOnlyStrings) return value.trim().isEmpty;
      if (stripEmptyStrings) return value.isEmpty;
    }
    if (stripEmptyCollections) {
      if (value is Map && value.isEmpty) return true;
      if (value is List && value.isEmpty) return true;
    }
    return false;
  }
}
