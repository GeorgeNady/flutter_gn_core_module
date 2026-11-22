//@GeneratedMicroModule;CoreCryptoPackageModule;package:core_crypto/src/di/crypto_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_crypto/src/crypto_manager/crypto_manager.dart' as _i650;
import 'package:core_crypto/src/di/crypto_micro_package.dart' as _i723;
import 'package:core_crypto/src/encoder/encoder.dart' as _i1063;
import 'package:core_crypto/src/encryption_provider/encryption_provider.dart'
    as _i238;
import 'package:core_crypto/src/jws/jws_generator.dart' as _i132;
import 'package:core_crypto/src/key_providers/key_providers.dart' as _i807;
import 'package:core_crypto/src/keystore_manager/keystore_manager.dart'
    as _i1071;
import 'package:core_utilities/core_utilities.dart' as _i873;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:injectable/injectable.dart' as _i526;

class CoreCryptoPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final coreCryptoModule = _$CoreCryptoModule();
    gh.lazySingleton<_i238.AesGcmEncryptionProvider>(
        () => _i238.AesGcmEncryptionProvider());
    gh.lazySingleton<_i238.AesCbcEncryptionProvider>(
        () => _i238.AesCbcEncryptionProvider());
    gh.lazySingleton<_i807.KeyPairProvider>(
        () => const _i807.KeyPairProviderImpl());
    gh.lazySingleton<_i238.HashingProvider>(() => _i238.HashingProviderImpl());
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => coreCryptoModule.secureStorage,
      instanceName: 'core_crypto_secure_storage',
    );
    gh.lazySingleton<_i807.KeyAgreementProvider>(
        () => _i807.EcdhKeyAgreementProviderImpl());
    gh.lazySingleton<_i1063.Encoder>(() => const _i1063.EncoderImpl());
    gh.lazySingleton<_i132.EncryptedTimestampGenerator>(
        () => _i132.EncryptedTimestampGeneratorImpl(
              gh<_i873.TimeUtilsProvider>(),
              gh<_i238.AesGcmEncryptionProvider>(),
              gh<_i1063.Encoder>(),
            ));
    gh.lazySingleton<_i807.SecretKeyProvider>(
        () => _i807.SecretKeyProviderImpl(gh<_i873.RandomizationProvider>()));
    gh.lazySingleton<_i1071.KeystoreManager>(() =>
        _i1071.SecureKeystoreManagerImpl(gh<_i558.FlutterSecureStorage>(
            instanceName: 'core_crypto_secure_storage')));
    gh.lazySingleton<_i132.JwsGenerator>(() => _i132.JwsGeneratorImpl(
          gh<_i1063.Encoder>(),
          gh<_i238.HashingProvider>(),
        ));
    gh.lazySingleton<_i650.CryptoManager>(() => _i650.CryptoManagerImpl(
          gh<_i238.AesGcmEncryptionProvider>(),
          gh<_i238.AesCbcEncryptionProvider>(),
          gh<_i238.HashingProvider>(),
          gh<_i807.SecretKeyProvider>(),
          gh<_i1071.KeystoreManager>(),
          gh<_i1063.Encoder>(),
        ));
  }
}

class _$CoreCryptoModule extends _i723.CoreCryptoModule {}
