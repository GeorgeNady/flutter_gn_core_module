import 'deep_link_matcher.dart';
import 'deep_link_route.dart';

/// Router-agnostic deep link resolver & pending-link buffer.
abstract interface class DeepLinkManager {
  void registerMatcher(DeepLinkMatcher matcher);

  DeepLinkRoute? resolve(Uri uri);

  void storePendingLink(DeepLinkRoute route);

  DeepLinkRoute? consumePendingLink();
}
