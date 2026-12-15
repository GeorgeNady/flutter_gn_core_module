//@GeneratedMicroModule;CorePersistencePackageModule;package:core_persistence/src/di/persistence_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_persistence/src/caching_manager/caching_manager.dart'
    as _i560;
import 'package:core_persistence/src/caching_manager/in_memory_caching_manager_impl.dart'
    as _i100;
import 'package:core_persistence/src/caching_manager/secure_caching_manager_impl.dart'
    as _i944;
import 'package:core_persistence/src/caching_manager/standard_caching_manager_impl.dart'
    as _i391;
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
    gh.lazySingleton<_i558.FlutterSecureStorage>(
        () => corePersistenceModule.secureStorage);
    gh.lazySingleton<_i460.SharedPreferencesAsync>(
        () => corePersistenceModule.sharedPreferencesAsync);
    gh.lazySingleton<_i560.CachingManager>(
      () => _i391.StandardCachingManagerImpl.di(
        gh<_i460.SharedPreferencesAsync>(),
        gh<_i873.Clock>(),
      ),
      instanceName: 'standard_caching_manager',
    );
    gh.lazySingleton<_i560.CachingManager>(
      () => _i944.SecureCachingManagerImpl.di(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i873.Clock>(),
      ),
      instanceName: 'secure_caching_manager',
    );
    gh.lazySingleton<_i560.CachingManager>(
      () => _i100.InMemoryCachingManagerImpl.di(gh<_i873.Clock>()),
      instanceName: 'in_memory_caching_manager',
    );
  }
}

class _$CorePersistenceModule extends _i940.CorePersistenceModule {}
