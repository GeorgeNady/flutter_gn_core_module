import 'deep_link_route.dart';

/// Strategy matcher registered by consuming apps to parse URIs into [DeepLinkRoute].
abstract interface class DeepLinkMatcher {
  DeepLinkRoute? match(Uri uri);
}
