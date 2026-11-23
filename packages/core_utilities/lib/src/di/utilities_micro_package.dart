import 'package:injectable/injectable.dart';

import '../errors/global_error_bus.dart';

/// Injectable microPackage entry point for `core_utilities`.
@InjectableInit.microPackage()
void initCoreUtilitiesMicroPackage() {}

@module
abstract class CoreUtilitiesModule {
  @lazySingleton
  GlobalErrorSender globalErrorSender(GlobalErrorBus bus) => bus;

  @lazySingleton
  GlobalErrorReceiver globalErrorReceiver(GlobalErrorBus bus) => bus;
}
