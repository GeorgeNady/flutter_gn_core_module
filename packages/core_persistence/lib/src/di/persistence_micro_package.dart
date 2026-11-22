import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Injectable microPackage entry point for `core_persistence`.
@InjectableInit.microPackage()
void initCorePersistenceMicroPackage() {}

@module
abstract class CorePersistenceModule {
  @Named('core_persistence_secure_storage')
  @lazySingleton
  FlutterSecureStorage get persistenceSecureStorage =>
      const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
      );
}
