import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Injectable microPackage entry point for `core_persistence`.
@InjectableInit.microPackage()
void initCorePersistenceMicroPackage() {}

@module
abstract class CorePersistenceModule {
  /// Uses FlutterSecureStorage's modern platform defaults (RSA OAEP + AES-GCM
  /// on Android, Keychain on iOS/macOS) without deprecated EncryptedSharedPreferences.
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  /// Modern asynchronous SharedPreferences API without stale in-memory cache.
  @lazySingleton
  SharedPreferencesAsync get sharedPreferencesAsync => SharedPreferencesAsync();
}
