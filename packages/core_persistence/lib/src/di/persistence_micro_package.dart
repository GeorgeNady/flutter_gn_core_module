import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Injectable microPackage entry point for `core_persistence`.
@InjectableInit.microPackage()
void initCorePersistenceMicroPackage() {}

@module
abstract class CorePersistenceModule {
  /// Uses FlutterSecureStorage's modern platform defaults (RSA OAEP + AES-GCM
  /// on Android, Keychain on iOS/macOS) without deprecated EncryptedSharedPreferences.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();
}
