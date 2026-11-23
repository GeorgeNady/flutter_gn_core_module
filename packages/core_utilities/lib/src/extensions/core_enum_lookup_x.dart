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
