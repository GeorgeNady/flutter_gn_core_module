import 'dart:async';

import 'package:injectable/injectable.dart';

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

/// Contract for reading, updating, and observing the active app locale.
abstract interface class LocaleManager {
  Language get currentLanguage;

  String get languageCode;

  bool get isRtl;

  Stream<Language> get languageStream;

  void setLanguage(Language language);

  Future<void> dispose();
}

@LazySingleton(as: LocaleManager)
class LocaleManagerImpl implements LocaleManager {
  LocaleManagerImpl();

  Language _currentLanguage = Language.english;
  final StreamController<Language> _controller =
      StreamController<Language>.broadcast();

  @override
  Language get currentLanguage => _currentLanguage;

  @override
  String get languageCode => _currentLanguage.code;

  @override
  bool get isRtl => _currentLanguage.isRtl;

  @override
  Stream<Language> get languageStream => _controller.stream;

  @override
  void setLanguage(Language language) {
    if (_currentLanguage == language) return;
    _currentLanguage = language;
    if (!_controller.isClosed) {
      _controller.add(language);
    }
  }

  @override
  @disposeMethod
  Future<void> dispose() => _controller.close();
}
