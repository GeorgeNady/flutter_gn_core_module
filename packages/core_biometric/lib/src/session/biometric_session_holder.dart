/// Ephemeral in-memory holder for an active biometric-authenticated session payload.
abstract interface class BiometricSessionHolder {
  void setSessionData(String value);

  String? getSessionData();

  bool get hasActiveSession;

  void clearSession();
}
