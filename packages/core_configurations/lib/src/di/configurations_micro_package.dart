import 'package:device_info_plus/device_info_plus.dart';
import 'package:injectable/injectable.dart';

/// Injectable microPackage entry point for `core_configurations`.
@InjectableInit.microPackage()
void initCoreConfigurationsMicroPackage() {}

@module
abstract class CoreConfigurationsModule {
  @lazySingleton
  DeviceInfoPlugin get deviceInfoPlugin => DeviceInfoPlugin();
}
