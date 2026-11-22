import 'package:injectable/injectable.dart';

import '../client/dio_factory.dart';

/// Injectable microPackage entry point for `core_networking`.
@InjectableInit.microPackage()
void initCoreNetworkingMicroPackage() {}

@module
abstract class CoreNetworkingModule {
  @lazySingleton
  DioFactory get dioFactory => const DioFactory();
}
