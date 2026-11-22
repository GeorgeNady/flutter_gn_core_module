import 'package:flutter/widgets.dart';

import 'screen_name_provider.dart';

/// Optional Flutter [NavigatorObserver] that automatically synchronizes
/// active route names with [ScreenNameProvider].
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
