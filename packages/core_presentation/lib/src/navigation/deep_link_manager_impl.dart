import 'package:injectable/injectable.dart';

import 'deep_link_manager.dart';
import 'deep_link_matcher.dart';
import 'deep_link_route.dart';

@LazySingleton(as: DeepLinkManager)
class DeepLinkManagerImpl implements DeepLinkManager {
  DeepLinkManagerImpl();

  final List<DeepLinkMatcher> _matchers = <DeepLinkMatcher>[];
  DeepLinkRoute? _pendingRoute;

  @override
  void registerMatcher(DeepLinkMatcher matcher) {
    if (!_matchers.contains(matcher)) _matchers.add(matcher);
  }

  @override
  DeepLinkRoute? resolve(Uri uri) {
    for (final matcher in _matchers) {
      final matched = matcher.match(uri);
      if (matched != null) return matched;
    }
    return null;
  }

  @override
  void storePendingLink(DeepLinkRoute route) {
    _pendingRoute = route;
  }

  @override
  DeepLinkRoute? consumePendingLink() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }
}
