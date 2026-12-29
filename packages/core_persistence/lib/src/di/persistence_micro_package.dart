import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Injectable microPackage entry point for `core_persistence`.
@InjectableInit.microPackage()
void initCorePersistenceMicroPackage() {}

@module
abstract class CorePersistenceModule {
  /// Uses FlutterSecureStorage's modern platform defaults (RSA OAEP + AES-GCM
  /// on Android, device-bound Keychain on iOS/macOS) without deprecated
  /// EncryptedSharedPreferences and excluded from cloud/encrypted backups.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
        mOptions: MacOsOptions(
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
      );

  /// Modern asynchronous SharedPreferences API without stale in-memory cache.
  @lazySingleton
  SharedPreferencesAsync get sharedPreferencesAsync => SharedPreferencesAsync();
}
