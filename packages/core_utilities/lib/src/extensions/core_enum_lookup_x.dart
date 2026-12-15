extension CoreEnumLookupX<T extends Enum> on Iterable<T> {
  T? byNameIgnoreCaseOrNull(String? name) {
    if (name == null) return null;
    final target = name.toLowerCase();
    for (final value in this) {
      if (value.name.toLowerCase() == target) return value;
    }
    return null;
  }
}
