import 'package:local_auth/local_auth.dart';

import '../models/biometric_auth_result.dart';
import '../models/biometric_prompt_info.dart';

/// Contract for checking device biometric capability and prompting the user.
abstract interface class BiometricProvider {
  Future<bool> isDeviceSupported();

  Future<bool> canCheckBiometrics();

  Future<bool> canAuthenticate();

  Future<List<BiometricType>> getAvailableBiometrics();

  Future<BiometricAuthResult> authenticate(BiometricPromptInfo promptInfo);

  Future<bool> stopAuthentication();
}
