import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:injectable/injectable.dart';

/// Injectable microPackage entry point for `core_device`.
@InjectableInit.microPackage()
void initCoreDeviceMicroPackage() {}

@module
abstract class CoreDeviceModule {
  @lazySingleton
  Connectivity get connectivity => Connectivity();

  @lazySingleton
  DeviceInfoPlugin get deviceInfoPlugin => DeviceInfoPlugin();
}
