//@GeneratedMicroModule;CorePersistencePackageModule;package:core_persistence/src/di/persistence_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_persistence/src/api_rate_limiter/api_rate_limiter.dart'
    as _i1012;
import 'package:core_persistence/src/caching_manager/caching_manager.dart'
    as _i560;
import 'package:core_persistence/src/di/persistence_micro_package.dart'
    as _i940;
import 'package:core_utilities/core_utilities.dart' as _i873;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

class CorePersistencePackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final corePersistenceModule = _$CorePersistenceModule();
    gh.lazySingleton<_i1012.BiometricSessionHolder>(
        () => _i1012.BiometricSessionHolderImpl());
    gh.lazySingleton<_i1012.ApiRateLimiter>(
        () => _i1012.ApiRateLimiterImpl(gh<_i873.TimeUtilsProvider>()));
    gh.lazySingleton<_i560.CachingManager>(
      () => _i560.InMemoryCachingManagerImpl(gh<_i873.TimeUtilsProvider>()),
      instanceName: 'in_memory_caching_manager',
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => corePersistenceModule.persistenceSecureStorage,
      instanceName: 'core_persistence_secure_storage',
    );
    gh.lazySingleton<_i560.CachingManager>(
      () => _i560.StandardCachingManagerImpl(
        gh<_i873.TimeUtilsProvider>(),
        preferences: gh<_i460.SharedPreferences>(),
      ),
      instanceName: 'standard_caching_manager',
    );
    gh.lazySingleton<_i560.CachingManager>(
      () => _i560.SecureCachingManagerImpl(
        gh<_i558.FlutterSecureStorage>(
            instanceName: 'core_persistence_secure_storage'),
        gh<_i873.TimeUtilsProvider>(),
      ),
      instanceName: 'secure_caching_manager',
    );
  }
}

class _$CorePersistenceModule extends _i940.CorePersistenceModule {}
