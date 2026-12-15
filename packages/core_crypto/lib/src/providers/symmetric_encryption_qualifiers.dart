/// Named DI qualifiers for [SymmetricEncryptionProvider] implementations.
abstract final class SymmetricEncryptionQualifiers {
  static const String aesGcm = 'aes_gcm_256';
  static const String aesCbcHmac = 'aes_cbc_hmac_sha256';
}
