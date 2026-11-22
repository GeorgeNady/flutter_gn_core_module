import 'dart:async';

import 'package:injectable/injectable.dart';

/// Centralized contract for tracking the currently visible screen name.
///
/// Used by analytics trackers, crash reporters, debug loggers, and
/// `core_networking` header interceptors (`Screen-Name` header).
abstract interface class ScreenNameProvider {
  void setScreenName(String screenName);

  String? getCurrentScreenName();

  void clearCurrentScreenName();

  /// Emits whenever the active screen name changes (or `null` when cleared).
  Stream<String?> get screenNameStream;

  Future<void> dispose();
}

@LazySingleton(as: ScreenNameProvider)
class ScreenNameProviderImpl implements ScreenNameProvider {
  ScreenNameProviderImpl();

  String? _currentScreenName;
  final StreamController<String?> _controller =
      StreamController<String?>.broadcast();

  @override
  void setScreenName(String screenName) {
    final trimmed = screenName.trim();
    if (trimmed.isEmpty) return;
    if (_currentScreenName == trimmed) return;
    _currentScreenName = trimmed;
    if (!_controller.isClosed) {
      _controller.add(_currentScreenName);
    }
  }

  @override
  String? getCurrentScreenName() => _currentScreenName;

  @override
  void clearCurrentScreenName() {
    if (_currentScreenName == null) return;
    _currentScreenName = null;
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  @override
  Stream<String?> get screenNameStream => _controller.stream;

  @override
  @disposeMethod
  Future<void> dispose() => _controller.close();
}
