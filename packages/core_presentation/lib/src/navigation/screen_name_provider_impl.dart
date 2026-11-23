import 'dart:async';

import 'package:injectable/injectable.dart';

import 'screen_name_provider.dart';

@LazySingleton(as: ScreenNameProvider)
class ScreenNameProviderImpl implements ScreenNameProvider {
  ScreenNameProviderImpl();

  String? _currentScreenName;
  final StreamController<String?> _controller =
      StreamController<String?>.broadcast();

  @override
  void setScreenName(String screenName) {
    final trimmed = screenName.trim();
    if (trimmed.isEmpty || _currentScreenName == trimmed) return;
    _currentScreenName = trimmed;
    if (!_controller.isClosed) _controller.add(_currentScreenName);
  }

  @override
  String? getCurrentScreenName() => _currentScreenName;

  @override
  void clearCurrentScreenName() {
    if (_currentScreenName == null) return;
    _currentScreenName = null;
    if (!_controller.isClosed) _controller.add(null);
  }

  @override
  Stream<String?> get screenNameStream => _controller.stream;

  @override
  @disposeMethod
  Future<void> dispose() => _controller.close();
}
