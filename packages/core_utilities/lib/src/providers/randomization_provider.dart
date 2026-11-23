import 'dart:typed_data';

/// Cryptographically secure randomization & UUID v4 provider.
abstract interface class RandomizationProvider {
  int nextInt(int max);

  Uint8List nextBytes(int length);

  String generateUuidV4();

  String generateAlphaNumeric(int length);
}
