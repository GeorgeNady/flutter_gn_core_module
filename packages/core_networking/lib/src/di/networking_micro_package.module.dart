//@GeneratedMicroModule;CoreNetworkingPackageModule;package:core_networking/src/di/networking_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_networking/src/caching/network_caching_manager.dart'
    as _i795;
import 'package:core_networking/src/call/safe_api_caller.dart' as _i568;
import 'package:core_networking/src/client/dio_factory.dart' as _i202;
import 'package:core_networking/src/di/networking_micro_package.dart' as _i807;
import 'package:core_networking/src/parsers/response_parser.dart' as _i1054;
import 'package:core_networking/src/rate_limiter/api_rate_limiter.dart'
    as _i197;
import 'package:core_utilities/core_utilities.dart' as _i873;
import 'package:injectable/injectable.dart' as _i526;

class CoreNetworkingPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreNetworkingModule = _$CoreNetworkingModule();
    gh.lazySingleton<_i202.DioFactory>(() => coreNetworkingModule.dioFactory);
    gh.lazySingleton<_i1054.GeneralBusinessErrorParser>(
        () => const _i1054.DefaultGeneralBusinessErrorParser());
    gh.lazySingleton<_i197.ApiRateLimiter>(
        () => _i197.ApiRateLimiterImpl(gh<_i873.TimeUtilsProvider>()));
    gh.lazySingleton<_i795.NetworkCachingManager>(
        () => _i795.NetworkCachingManagerImpl(gh<_i873.TimeUtilsProvider>()));
    gh.lazySingleton<_i1054.ResponseParser>(() =>
        _i1054.DefaultResponseParser(gh<_i1054.GeneralBusinessErrorParser>()));
    gh.lazySingleton<_i568.SafeApiCaller>(
        () => _i568.SafeApiCallerImpl(gh<_i1054.ResponseParser>()));
  }
}

class _$CoreNetworkingModule extends _i807.CoreNetworkingModule {}
