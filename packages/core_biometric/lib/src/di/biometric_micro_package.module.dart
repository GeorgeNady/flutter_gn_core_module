//@GeneratedMicroModule;CoreBiometricPackageModule;package:core_biometric/src/di/biometric_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_biometric/src/authentication/biometric_provider.dart'
    as _i629;
import 'package:core_biometric/src/crypto/biometric_crypto_provider.dart'
    as _i979;
import 'package:core_biometric/src/di/biometric_micro_package.dart' as _i192;
import 'package:core_crypto/core_crypto.dart' as _i895;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_auth/local_auth.dart' as _i152;

class CoreBiometricPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreBiometricModule = _$CoreBiometricModule();
    gh.lazySingleton<_i152.LocalAuthentication>(
        () => coreBiometricModule.localAuthentication);
    gh.lazySingleton<_i629.BiometricProvider>(
        () => _i629.BiometricProviderImpl(gh<_i152.LocalAuthentication>()));
    gh.lazySingleton<_i979.BiometricCryptoProvider>(
        () => _i979.BiometricCryptoProviderImpl(
              gh<_i629.BiometricProvider>(),
              gh<_i895.CryptoManager>(),
              gh<_i895.KeystoreManager>(),
              gh<_i895.Encoder>(),
            ));
  }
}

class _$CoreBiometricModule extends _i192.CoreBiometricModule {}
