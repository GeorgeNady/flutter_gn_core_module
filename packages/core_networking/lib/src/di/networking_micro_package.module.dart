//@GeneratedMicroModule;CoreNetworkingPackageModule;package:core_networking/src/di/networking_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_networking/src/call/safe_api_caller.dart' as _i568;
import 'package:core_networking/src/call/safe_api_caller_impl.dart' as _i126;
import 'package:core_networking/src/client/dio_factory.dart' as _i202;
import 'package:core_networking/src/di/networking_micro_package.dart' as _i807;
import 'package:core_networking/src/parsers/default_error_response_parser.dart'
    as _i537;
import 'package:core_networking/src/parsers/default_response_parser.dart'
    as _i637;
import 'package:core_networking/src/parsers/error_response_parser.dart'
    as _i214;
import 'package:core_networking/src/parsers/response_parser.dart' as _i1054;
import 'package:injectable/injectable.dart' as _i526;

class CoreNetworkingPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreNetworkingModule = _$CoreNetworkingModule();
    gh.lazySingleton<_i202.DioFactory>(() => coreNetworkingModule.dioFactory);
    gh.lazySingleton<_i214.ErrorResponseParser>(
        () => const _i537.DefaultErrorResponseParser());
    gh.lazySingleton<_i1054.ResponseParser>(
        () => _i637.DefaultResponseParser(gh<_i214.ErrorResponseParser>()));
    gh.lazySingleton<_i568.SafeApiCaller>(
        () => _i126.SafeApiCallerImpl(gh<_i1054.ResponseParser>()));
  }
}

class _$CoreNetworkingModule extends _i807.CoreNetworkingModule {}
