/// Abstract provider for environment-specific API & asset base URLs.
abstract interface class UrlsProvider {
  String get apiBaseUrl;

  String? get assetsBaseUrl;

  String? resolveUrl(String key);
}
