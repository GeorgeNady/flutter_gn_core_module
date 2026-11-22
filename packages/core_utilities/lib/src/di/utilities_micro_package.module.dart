//@GeneratedMicroModule;CoreUtilitiesPackageModule;package:core_utilities/src/di/utilities_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:core_utilities/src/connectivity/connectivity_monitor.dart'
    as _i438;
import 'package:core_utilities/src/di/utilities_micro_package.dart' as _i35;
import 'package:core_utilities/src/errors/global_error_bus.dart' as _i190;
import 'package:core_utilities/src/localization/locale_manager.dart' as _i837;
import 'package:core_utilities/src/providers/count_down_timer_provider.dart'
    as _i796;
import 'package:core_utilities/src/providers/json_mapping_provider.dart'
    as _i211;
import 'package:core_utilities/src/providers/number_formatting_provider.dart'
    as _i494;
import 'package:core_utilities/src/providers/randomization_provider.dart'
    as _i333;
import 'package:core_utilities/src/providers/time_utils_provider.dart' as _i134;
import 'package:injectable/injectable.dart' as _i526;

class CoreUtilitiesPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreUtilitiesModule = _$CoreUtilitiesModule();
    gh.lazySingleton<_i895.Connectivity>(
        () => coreUtilitiesModule.connectivity);
    gh.lazySingleton<_i190.GlobalErrorBus>(
      () => _i190.GlobalErrorBus(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i796.CountDownTimerProvider>(
        () => const _i796.CountDownTimerProviderImpl());
    gh.lazySingleton<_i333.RandomizationProvider>(
        () => _i333.RandomizationProviderImpl());
    gh.lazySingleton<_i134.TimeUtilsProvider>(
        () => const _i134.TimeUtilsProviderImpl());
    gh.lazySingleton<_i494.NumberFormattingProvider>(
        () => const _i494.NumberFormattingProviderImpl());
    gh.lazySingleton<_i837.LocaleManager>(
      () => _i837.LocaleManagerImpl(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i211.JsonMappingProvider>(
        () => const _i211.JsonMappingProviderImpl());
    gh.lazySingleton<_i438.ConnectivityMonitor>(
        () => _i438.ConnectivityMonitorImpl(gh<_i895.Connectivity>()));
    gh.lazySingleton<_i190.GlobalErrorSender>(() =>
        coreUtilitiesModule.globalErrorSender(gh<_i190.GlobalErrorBus>()));
    gh.lazySingleton<_i190.GlobalErrorReceiver>(() =>
        coreUtilitiesModule.globalErrorReceiver(gh<_i190.GlobalErrorBus>()));
  }
}

class _$CoreUtilitiesModule extends _i35.CoreUtilitiesModule {}
