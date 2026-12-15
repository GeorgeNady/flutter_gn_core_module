//@GeneratedMicroModule;CoreUtilitiesPackageModule;package:core_utilities/src/di/utilities_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_utilities/src/clock/clock.dart' as _i70;
import 'package:core_utilities/src/clock/system_clock.dart' as _i480;
import 'package:core_utilities/src/random/secure_random_provider.dart' as _i38;
import 'package:core_utilities/src/random/secure_random_provider_impl.dart'
    as _i228;
import 'package:injectable/injectable.dart' as _i526;

class CoreUtilitiesPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i38.SecureRandomProvider>(
        () => _i228.SecureRandomProviderImpl());
    gh.lazySingleton<_i70.Clock>(() => const _i480.SystemClock());
  }
}
