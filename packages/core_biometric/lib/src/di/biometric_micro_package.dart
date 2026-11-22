import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

/// Injectable microPackage entry point for `core_biometric`.
@InjectableInit.microPackage()
void initCoreBiometricMicroPackage() {}

@module
abstract class CoreBiometricModule {
  @lazySingleton
  LocalAuthentication get localAuthentication => LocalAuthentication();
}
