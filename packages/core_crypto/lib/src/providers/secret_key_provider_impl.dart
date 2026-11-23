import 'dart:typed_data';

import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

import 'secret_key_provider.dart';

@LazySingleton(as: SecretKeyProvider)
class SecretKeyProviderImpl implements SecretKeyProvider {
  const SecretKeyProviderImpl(this._randomizationProvider);

  final RandomizationProvider _randomizationProvider;

  @override
  Uint8List generateSecretKey({int lengthBytes = 32}) =>
      _randomizationProvider.nextBytes(lengthBytes);

  @override
  Uint8List generateIv({int lengthBytes = 12}) =>
      _randomizationProvider.nextBytes(lengthBytes);
}
