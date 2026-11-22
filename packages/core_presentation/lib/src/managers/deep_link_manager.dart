import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// Parsed deep link destination independent of any specific router library.
class DeepLinkRoute extends Equatable {
  const DeepLinkRoute({
    required this.path,
    this.queryParameters = const <String, String>{},
    this.requiresAuthentication = true,
  });

  final String path;
  final Map<String, String> queryParameters;
  final bool requiresAuthentication;

  @override
  List<Object?> get props => [path, queryParameters, requiresAuthentication];
}

/// Strategy matcher registered by consuming apps to parse domain URIs into [DeepLinkRoute].
abstract interface class DeepLinkMatcher {
  DeepLinkRoute? match(Uri uri);
}

/// Domain-agnostic deep link resolver & pending-link buffer (for deferred auth flows).
abstract interface class DeepLinkManager {
  void registerMatcher(DeepLinkMatcher matcher);

  DeepLinkRoute? resolve(Uri uri);

  void storePendingLink(DeepLinkRoute route);

  DeepLinkRoute? consumePendingLink();
}

@LazySingleton(as: DeepLinkManager)
class DeepLinkManagerImpl implements DeepLinkManager {
  DeepLinkManagerImpl();

  final List<DeepLinkMatcher> _matchers = <DeepLinkMatcher>[];
  DeepLinkRoute? _pendingRoute;

  @override
  void registerMatcher(DeepLinkMatcher matcher) {
    if (!_matchers.contains(matcher)) {
      _matchers.add(matcher);
    }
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
