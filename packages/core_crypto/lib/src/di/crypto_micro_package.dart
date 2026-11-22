import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Injectable microPackage entry point for `core_crypto`.
@InjectableInit.microPackage()
void initCoreCryptoMicroPackage() {}

@module
abstract class CoreCryptoModule {
  @Named('core_crypto_secure_storage')
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
      );
}
