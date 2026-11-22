//@GeneratedMicroModule;CoreConfigurationsPackageModule;package:core_configurations/src/di/configurations_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_configurations/src/configuration_manager/configuration_manager.dart'
    as _i409;
import 'package:core_configurations/src/device_config/device_info_provider.dart'
    as _i397;
import 'package:core_configurations/src/di/configurations_micro_package.dart'
    as _i127;
import 'package:core_configurations/src/hmac/signature_provider.dart' as _i753;
import 'package:device_info_plus/device_info_plus.dart' as _i833;
import 'package:injectable/injectable.dart' as _i526;

class CoreConfigurationsPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreConfigurationsModule = _$CoreConfigurationsModule();
    gh.lazySingleton<_i833.DeviceInfoPlugin>(
        () => coreConfigurationsModule.deviceInfoPlugin);
    gh.lazySingleton<_i409.ConfigurationManager>(
        () => _i409.ConfigurationManagerImpl());
    gh.lazySingleton<_i753.SignatureProvider>(
        () => const _i753.HmacSha256SignatureProvider());
    gh.lazySingleton<_i397.DeviceInfoProvider>(
        () => _i397.DeviceInfoProviderImpl(gh<_i833.DeviceInfoPlugin>()));
  }
}

class _$CoreConfigurationsModule extends _i127.CoreConfigurationsModule {}
