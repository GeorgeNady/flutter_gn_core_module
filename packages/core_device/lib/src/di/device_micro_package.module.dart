//@GeneratedMicroModule;CoreDevicePackageModule;package:core_device/src/di/device_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:core_device/src/connectivity/connectivity_monitor_impl.dart'
    as _i536;
import 'package:core_device/src/device_info/device_info_provider.dart' as _i234;
import 'package:core_device/src/device_info/device_info_provider_impl.dart'
    as _i839;
import 'package:core_device/src/di/device_micro_package.dart' as _i555;
import 'package:core_utilities/core_utilities.dart' as _i873;
import 'package:device_info_plus/device_info_plus.dart' as _i833;
import 'package:injectable/injectable.dart' as _i526;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart'
    as _i161;

class CoreDevicePackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreDeviceModule = _$CoreDeviceModule();
    gh.lazySingleton<_i895.Connectivity>(() => coreDeviceModule.connectivity);
    gh.lazySingleton<_i161.InternetConnection>(
        () => coreDeviceModule.internetConnection);
    gh.lazySingleton<_i833.DeviceInfoPlugin>(
        () => coreDeviceModule.deviceInfoPlugin);
    gh.lazySingleton<_i234.DeviceInfoProvider>(
        () => _i839.DeviceInfoProviderImpl.di(gh<_i833.DeviceInfoPlugin>()));
    gh.lazySingleton<_i873.ConnectivityMonitor>(
        () => _i536.ConnectivityMonitorImpl(
              gh<_i895.Connectivity>(),
              gh<_i161.InternetConnection>(),
            ));
  }
}

class _$CoreDeviceModule extends _i555.CoreDeviceModule {}
