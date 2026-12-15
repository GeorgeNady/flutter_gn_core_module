import 'dart:math';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import 'secure_random_provider.dart';

/// [SecureRandomProvider] backed by [Random.secure].
@LazySingleton(as: SecureRandomProvider)
class SecureRandomProviderImpl implements SecureRandomProvider {
  SecureRandomProviderImpl() : _random = Random.secure();

  final Random _random;

  @override
  int nextInt(int max) {
    if (max <= 0) {
      throw RangeError.value(max, 'max', 'Must be greater than zero');
    }
    return _random.nextInt(max);
  }

  @override
  Uint8List nextBytes(int length) {
    RangeError.checkNotNegative(length, 'length');
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = _random.nextInt(256);
    }
    return bytes;
  }
}
