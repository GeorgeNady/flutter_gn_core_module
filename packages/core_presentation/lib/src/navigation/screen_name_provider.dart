/// Tracks the currently visible screen name for analytics, crash context,
/// debugging, and optional `Screen-Name` headers.
abstract interface class ScreenNameProvider {
  void setScreenName(String screenName);

  String? getCurrentScreenName();

  void clearCurrentScreenName();

  Stream<String?> get screenNameStream;

  Future<void> dispose();
}
