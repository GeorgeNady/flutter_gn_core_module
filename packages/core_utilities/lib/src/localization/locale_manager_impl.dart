import 'dart:async';

import 'package:injectable/injectable.dart';

import 'language.dart';
import 'locale_manager.dart';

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
    if (!_controller.isClosed) _controller.add(language);
  }

  @override
  @disposeMethod
  Future<void> dispose() => _controller.close();
}
