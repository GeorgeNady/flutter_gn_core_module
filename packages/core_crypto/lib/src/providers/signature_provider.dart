/// Contract for generating and verifying request HMAC signatures.
abstract interface class SignatureProvider {
  Future<String> sign({
    required String payload,
    required String secret,
  });

  Future<bool> verify({
    required String payload,
    required String secret,
    required String signature,
  });
}
