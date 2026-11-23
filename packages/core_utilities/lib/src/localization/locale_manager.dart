import 'language.dart';

/// Contract for reading, updating, and observing the active app locale.
abstract interface class LocaleManager {
  Language get currentLanguage;

  String get languageCode;

  bool get isRtl;

  Stream<Language> get languageStream;

  void setLanguage(Language language);

  Future<void> dispose();
}
