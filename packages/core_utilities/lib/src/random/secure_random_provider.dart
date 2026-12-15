import 'dart:typed_data';

/// Cryptographically secure random number and byte generator.
abstract interface class SecureRandomProvider {
  int nextInt(int max);

  Uint8List nextBytes(int length);
}
