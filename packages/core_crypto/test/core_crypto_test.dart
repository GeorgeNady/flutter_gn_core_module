import 'dart:convert';
import 'dart:typed_data';

import 'package:core_crypto/core_crypto.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:test/test.dart';

class _InMemoryKeystore implements KeystoreManager {
  final Map<String, String> _keys = <String, String>{};

  @override
  Future<bool> containsKey(String alias) async => _keys.containsKey(alias);

  @override
  Future<void> deleteAll() async => _keys.clear();

  @override
  Future<void> deleteKey(String alias) async => _keys.remove(alias);

  @override
  Future<String?> getKey(String alias) async => _keys[alias];

  @override
  Future<void> saveKey(String alias, String encodedKey) async =>
      _keys[alias] = encodedKey;
}

void main() {
  final randomProvider = RandomizationProviderImpl();
  final secretKeyProvider = SecretKeyProviderImpl(randomProvider);
  final aesGcm = AesGcmEncryptionProvider();
  final aesCbc = AesCbcEncryptionProvider();
  final hashing = HashingProviderImpl();
  const encoder = EncoderImpl();
  final keystore = _InMemoryKeystore();
  final cryptoManager = CryptoManagerImpl(
    aesGcm,
    aesCbc,
    hashing,
    secretKeyProvider,
    encoder,
  );

  test('AES-GCM and AES-CBC round-trip encryption/decryption', () async {
    final key = await cryptoManager.getOrCreateKey(
      alias: 'session_key',
      keystore: keystore,
    );
    expect(key.length, 32);

    final gcmPayload = await cryptoManager.encryptText(
      plainText: 'Sensitive payload 123',
      secretKey: key,
      algorithm: CryptoAlgorithm.aesGcm256,
    );
    expect(
      await cryptoManager.decryptText(
        payload: gcmPayload,
        secretKey: key,
        algorithm: CryptoAlgorithm.aesGcm256,
      ),
      'Sensitive payload 123',
    );

    final cbcPayload = await cryptoManager.encryptText(
      plainText: 'CBC payload 456',
      secretKey: key,
      algorithm: CryptoAlgorithm.aesCbcPkcs7,
    );
    expect(
      await cryptoManager.decryptText(
        payload: cbcPayload,
        secretKey: key,
        algorithm: CryptoAlgorithm.aesCbcPkcs7,
      ),
      'CBC payload 456',
    );
  });

  test('HMAC-SHA256 SignatureProvider signs and verifies deterministically',
      () async {
    final signer = HmacSha256SignatureProvider(hashing, encoder);
    final sig1 = await signer.sign(payload: 'hello', secret: 'secret');
    final sig2 = await signer.sign(payload: 'hello', secret: 'secret');
    expect(sig1, sig2);
    expect(
      await signer.verify(payload: 'hello', secret: 'secret', signature: sig1),
      isTrue,
    );
    expect(
      await signer.verify(
        payload: 'tampered',
        secret: 'secret',
        signature: sig1,
      ),
      isFalse,
    );
  });

  test('Non-blocking RSA-OAEP-SHA256 round-trip encryption/decryption',
      () async {
    const keyPairProvider = KeyPairProviderImpl();
    final pair = await keyPairProvider.generateRsaKeyPair(bitLength: 1024);
    final clear = Uint8List.fromList(utf8.encode('rsa-secret'));
    final encrypted = keyPairProvider.encryptRsaOaep(
      plainText: clear,
      publicKey: pair.publicKey,
    );
    final decrypted = keyPairProvider.decryptRsaOaep(
      cipherText: encrypted,
      privateKey: pair.privateKey,
    );
    expect(utf8.decode(decrypted), 'rsa-secret');
  });

  test('ECDH X25519 derives identical shared secret on both sides', () async {
    final ecdh = EcdhKeyAgreementProviderImpl();
    final alice = await ecdh.generateKeyPair();
    final bob = await ecdh.generateKeyPair();

    final aliceSecret = await ecdh.deriveSharedSecret(
      localKeyPair: alice,
      remotePublicKey: await bob.extractPublicKey(),
    );
    final bobSecret = await ecdh.deriveSharedSecret(
      localKeyPair: bob,
      remotePublicKey: await alice.extractPublicKey(),
    );
    expect(aliceSecret, bobSecret);
  });

  test('JWS HS256 generates and verifies tokens', () async {
    final jws = JwsGeneratorImpl(encoder, hashing);
    final secret = utf8.encode('super-secret-signing-key');
    final token = await jws.generateHs256(
      payload: <String, dynamic>{'sub': 'user-1', 'role': 'admin'},
      secretKey: secret,
    );

    expect(token.split('.').length, 3);
    expect(await jws.verifyHs256(token: token, secretKey: secret), isTrue);
    expect(
      await jws.verifyHs256(token: token, secretKey: utf8.encode('wrong-key')),
      isFalse,
    );
  });
}
