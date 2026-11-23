//@GeneratedMicroModule;CoreCryptoPackageModule;package:core_crypto/src/di/crypto_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_crypto/src/crypto_manager/crypto_manager.dart' as _i650;
import 'package:core_crypto/src/crypto_manager/crypto_manager_impl.dart'
    as _i709;
import 'package:core_crypto/src/encoder/encoder.dart' as _i1063;
import 'package:core_crypto/src/encoder/encoder_impl.dart' as _i586;
import 'package:core_crypto/src/jws/jws_generator.dart' as _i132;
import 'package:core_crypto/src/jws/jws_generator_impl.dart' as _i957;
import 'package:core_crypto/src/providers/aes_cbc_encryption_provider.dart'
    as _i901;
import 'package:core_crypto/src/providers/aes_gcm_encryption_provider.dart'
    as _i732;
import 'package:core_crypto/src/providers/ecdh_key_agreement_provider_impl.dart'
    as _i804;
import 'package:core_crypto/src/providers/hashing_provider.dart' as _i1066;
import 'package:core_crypto/src/providers/hashing_provider_impl.dart' as _i912;
import 'package:core_crypto/src/providers/hmac_sha256_signature_provider.dart'
    as _i544;
import 'package:core_crypto/src/providers/key_agreement_provider.dart' as _i503;
import 'package:core_crypto/src/providers/key_pair_provider.dart' as _i82;
import 'package:core_crypto/src/providers/key_pair_provider_impl.dart' as _i533;
import 'package:core_crypto/src/providers/secret_key_provider.dart' as _i214;
import 'package:core_crypto/src/providers/secret_key_provider_impl.dart'
    as _i864;
import 'package:core_crypto/src/providers/signature_provider.dart' as _i618;
import 'package:core_utilities/core_utilities.dart' as _i873;
import 'package:injectable/injectable.dart' as _i526;

class CoreCryptoPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i901.AesCbcEncryptionProvider>(
        () => _i901.AesCbcEncryptionProvider());
    gh.lazySingleton<_i732.AesGcmEncryptionProvider>(
        () => _i732.AesGcmEncryptionProvider());
    gh.lazySingleton<_i1066.HashingProvider>(() => _i912.HashingProviderImpl());
    gh.lazySingleton<_i82.KeyPairProvider>(
        () => const _i533.KeyPairProviderImpl());
    gh.lazySingleton<_i503.KeyAgreementProvider>(
        () => _i804.EcdhKeyAgreementProviderImpl());
    gh.lazySingleton<_i1063.Encoder>(() => const _i586.EncoderImpl());
    gh.lazySingleton<_i618.SignatureProvider>(
        () => _i544.HmacSha256SignatureProvider(
              gh<_i1066.HashingProvider>(),
              gh<_i1063.Encoder>(),
            ));
    gh.lazySingleton<_i214.SecretKeyProvider>(
        () => _i864.SecretKeyProviderImpl(gh<_i873.RandomizationProvider>()));
    gh.lazySingleton<_i132.JwsGenerator>(() => _i957.JwsGeneratorImpl(
          gh<_i1063.Encoder>(),
          gh<_i1066.HashingProvider>(),
        ));
    gh.lazySingleton<_i650.CryptoManager>(() => _i709.CryptoManagerImpl(
          gh<_i732.AesGcmEncryptionProvider>(),
          gh<_i901.AesCbcEncryptionProvider>(),
          gh<_i1066.HashingProvider>(),
          gh<_i214.SecretKeyProvider>(),
          gh<_i1063.Encoder>(),
        ));
  }
}
