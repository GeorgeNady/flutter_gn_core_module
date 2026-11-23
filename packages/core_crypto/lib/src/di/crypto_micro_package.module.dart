//@GeneratedMicroModule;CoreCryptoPackageModule;package:core_crypto/src/di/crypto_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_crypto/src/crypto_manager/crypto_manager.dart' as _i650;
import 'package:core_crypto/src/encoder/encoder.dart' as _i1063;
import 'package:core_crypto/src/jws/jws_generator.dart' as _i132;
import 'package:core_crypto/src/providers/key_providers.dart' as _i198;
import 'package:core_crypto/src/providers/symmetric_and_hashing.dart' as _i707;
import 'package:core_utilities/core_utilities.dart' as _i873;
import 'package:injectable/injectable.dart' as _i526;

class CoreCryptoPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i707.AesGcmEncryptionProvider>(
        () => _i707.AesGcmEncryptionProvider());
    gh.lazySingleton<_i707.AesCbcEncryptionProvider>(
        () => _i707.AesCbcEncryptionProvider());
    gh.lazySingleton<_i707.HashingProvider>(() => _i707.HashingProviderImpl());
    gh.lazySingleton<_i198.KeyPairProvider>(
        () => const _i198.KeyPairProviderImpl());
    gh.lazySingleton<_i198.KeyAgreementProvider>(
        () => _i198.EcdhKeyAgreementProviderImpl());
    gh.lazySingleton<_i1063.Encoder>(() => const _i1063.EncoderImpl());
    gh.lazySingleton<_i132.JwsGenerator>(() => _i132.JwsGeneratorImpl(
          gh<_i1063.Encoder>(),
          gh<_i707.HashingProvider>(),
        ));
    gh.lazySingleton<_i198.SecretKeyProvider>(
        () => _i198.SecretKeyProviderImpl(gh<_i873.RandomizationProvider>()));
    gh.lazySingleton<_i707.SignatureProvider>(
        () => _i707.HmacSha256SignatureProvider(
              gh<_i707.HashingProvider>(),
              gh<_i1063.Encoder>(),
            ));
    gh.lazySingleton<_i650.CryptoManager>(() => _i650.CryptoManagerImpl(
          gh<_i707.AesGcmEncryptionProvider>(),
          gh<_i707.AesCbcEncryptionProvider>(),
          gh<_i707.HashingProvider>(),
          gh<_i198.SecretKeyProvider>(),
          gh<_i1063.Encoder>(),
        ));
  }
}
