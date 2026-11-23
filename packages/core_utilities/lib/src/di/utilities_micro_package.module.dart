//@GeneratedMicroModule;CoreUtilitiesPackageModule;package:core_utilities/src/di/utilities_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_utilities/src/config/configuration_manager.dart' as _i952;
import 'package:core_utilities/src/di/utilities_micro_package.dart' as _i35;
import 'package:core_utilities/src/errors/global_error_bus.dart' as _i190;
import 'package:core_utilities/src/localization/locale_manager.dart' as _i837;
import 'package:core_utilities/src/providers/core_providers.dart' as _i586;
import 'package:injectable/injectable.dart' as _i526;

class CoreUtilitiesPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreUtilitiesModule = _$CoreUtilitiesModule();
    gh.lazySingleton<_i190.GlobalErrorBus>(
      () => _i190.GlobalErrorBus(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i586.TimeUtilsProvider>(
        () => const _i586.TimeUtilsProviderImpl());
    gh.lazySingleton<_i586.RandomizationProvider>(
        () => _i586.RandomizationProviderImpl());
    gh.lazySingleton<_i952.ConfigurationManager>(
        () => _i952.ConfigurationManagerImpl());
    gh.lazySingleton<_i837.LocaleManager>(
      () => _i837.LocaleManagerImpl(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i586.NumberFormattingProvider>(
        () => const _i586.NumberFormattingProviderImpl());
    gh.lazySingleton<_i190.GlobalErrorSender>(() =>
        coreUtilitiesModule.globalErrorSender(gh<_i190.GlobalErrorBus>()));
    gh.lazySingleton<_i190.GlobalErrorReceiver>(() =>
        coreUtilitiesModule.globalErrorReceiver(gh<_i190.GlobalErrorBus>()));
  }
}

class _$CoreUtilitiesModule extends _i35.CoreUtilitiesModule {}
