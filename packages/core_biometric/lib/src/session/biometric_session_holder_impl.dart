import 'package:injectable/injectable.dart';

import 'biometric_session_holder.dart';

@LazySingleton(as: BiometricSessionHolder)
class BiometricSessionHolderImpl implements BiometricSessionHolder {
  BiometricSessionHolderImpl();

  String? _sessionData;

  @override
  void setSessionData(String value) {
    _sessionData = value;
  }

  @override
  String? getSessionData() => _sessionData;

  @override
  bool get hasActiveSession =>
      _sessionData != null && _sessionData!.isNotEmpty;

  @override
  void clearSession() {
    _sessionData = null;
  }
}
