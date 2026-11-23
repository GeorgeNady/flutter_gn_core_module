extension CoreNullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;

  bool get isNotNullOrBlank => !isNullOrBlank;

  String orEmpty() => this ?? '';
}
