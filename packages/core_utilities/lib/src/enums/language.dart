/// Supported application language descriptors.
enum Language {
  english(code: 'en', isRtl: false),
  arabic(code: 'ar', isRtl: true),
  french(code: 'fr', isRtl: false),
  spanish(code: 'es', isRtl: false),
  german(code: 'de', isRtl: false);

  const Language({required this.code, required this.isRtl});

  final String code;
  final bool isRtl;

  static Language fromCode(String code, {Language fallback = Language.english}) {
    final normalized = code.trim().toLowerCase().split(RegExp('[-_]')).first;
    for (final lang in Language.values) {
      if (lang.code == normalized) return lang;
    }
    return fallback;
  }
}

/// Application theme / UI brightness preference.
enum UiMode {
  light,
  dark,
  system,
}
