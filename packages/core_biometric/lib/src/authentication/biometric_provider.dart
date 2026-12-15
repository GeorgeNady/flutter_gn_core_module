import '../enums/biometric_capability_type.dart';
import '../models/biometric_auth_result.dart';
import '../models/biometric_prompt_info.dart';

/// Library-agnostic contract for checking device biometric capability and
/// prompting the user for authentication.
abstract interface class BiometricProvider {
  Future<bool> isDeviceSupported();

  Future<bool> canCheckBiometrics();

  /// Returns `true` when the device can satisfy authentication for the given
  /// [biometricOnly] mode. When [biometricOnly] is `false`, device PIN/pattern/
  /// passcode authentication is sufficient even if no biometrics are enrolled.
  Future<bool> canAuthenticate({bool biometricOnly = true});

  Future<List<BiometricCapabilityType>> getAvailableBiometrics();

  Future<BiometricAuthResult> authenticate(BiometricPromptInfo promptInfo);

  Future<bool> stopAuthentication();
}
