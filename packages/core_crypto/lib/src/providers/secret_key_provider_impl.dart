import 'dart:typed_data';

import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

import 'secret_key_provider.dart';

@LazySingleton(as: SecretKeyProvider)
class SecretKeyProviderImpl implements SecretKeyProvider {
  const SecretKeyProviderImpl(this._randomProvider);

  final SecureRandomProvider _randomProvider;

  @override
  Uint8List generateSecretKey({int lengthBytes = 32}) =>
      _randomProvider.nextBytes(lengthBytes);

  @override
  Uint8List generateIv({int lengthBytes = 12}) =>
      _randomProvider.nextBytes(lengthBytes);
}
