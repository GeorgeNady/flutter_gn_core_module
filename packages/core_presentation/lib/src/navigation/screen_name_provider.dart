import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

/// Tracks the currently visible screen name for analytics, crash context,
/// debugging, and optional `Screen-Name` headers (via your app's `HeadersProvider`).
abstract interface class ScreenNameProvider {
  void setScreenName(String screenName);

  String? getCurrentScreenName();

  void clearCurrentScreenName();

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

/// Flutter [NavigatorObserver] synchronizing active route names with [ScreenNameProvider].
class RouteScreenNameObserver extends NavigatorObserver {
  RouteScreenNameObserver(
    this._screenNameProvider, {
    String? Function(Route<dynamic> route)? nameExtractor,
  }) : _nameExtractor = nameExtractor ?? _defaultNameExtractor;

  final ScreenNameProvider _screenNameProvider;
  final String? Function(Route<dynamic> route) _nameExtractor;

  static String? _defaultNameExtractor(Route<dynamic> route) =>
      route.settings.name;

  void _updateFromRoute(Route<dynamic>? route) {
    if (route == null) {
      _screenNameProvider.clearCurrentScreenName();
      return;
    }
    final name = _nameExtractor(route);
    if (name != null && name.trim().isNotEmpty) {
      _screenNameProvider.setScreenName(name);
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _updateFromRoute(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _updateFromRoute(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _updateFromRoute(previousRoute);
  }
}
