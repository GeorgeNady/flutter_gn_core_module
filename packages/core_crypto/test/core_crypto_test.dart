import 'dart:convert';
import 'dart:typed_data';

import 'package:core_crypto/core_crypto.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:core_utilities/testing.dart';
import 'package:test/test.dart';

void main() {
  final randomProvider = SecureRandomProviderImpl();
  final secretKeyProvider = SecretKeyProviderImpl(randomProvider);
  final aesGcm = AesGcmEncryptionProvider();
  final aesCbc = AesCbcEncryptionProvider();
  final hashing = HashingProviderImpl();
  final cryptoManager = CryptoManagerImpl(aesGcm, aesCbc, hashing);

  group('CryptoEncoder & ConstantTimeEquals', () {
    test('encodes and decodes base64, base64url, and hex', () {
      final bytes = utf8.encode('hello-crypto');
      expect(
        CryptoEncoder.decodeBase64(CryptoEncoder.encodeBase64(bytes)),
        equals(bytes),
      );
      expect(
        CryptoEncoder.decodeBase64Url(CryptoEncoder.encodeBase64Url(bytes)),
        equals(bytes),
      );
      expect(
        CryptoEncoder.decodeHex(CryptoEncoder.encodeHex(bytes)),
        equals(bytes),
      );
    });

    test('constant-time equality matches bytes and strings', () {
      expect(ConstantTimeEquals.bytes([1, 2, 3], [1, 2, 3]), isTrue);
      expect(ConstantTimeEquals.bytes([1, 2, 3], [1, 2, 4]), isFalse);
      expect(ConstantTimeEquals.strings('abc', 'abc'), isTrue);
      expect(ConstantTimeEquals.strings('abc', 'abd'), isFalse);
    });
  });

  group('Symmetric encryption', () {
    test('AES-256-GCM round-trips with AAD', () async {
      final key = secretKeyProvider.generateSecretKey();
      final aad = utf8.encode('context-header');
      final payload = await cryptoManager.encryptText(
        plainText: 'top secret payload',
        secretKey: key,
        aad: aad,
      );
      final decrypted = await cryptoManager.decryptText(
        payload: payload,
        secretKey: key,
        aad: aad,
      );
      expect(decrypted, 'top secret payload');
    });

    test('AES-256-CBC-HMAC round-trips without AAD and rejects AAD', () async {
      final key = secretKeyProvider.generateSecretKey();
      final payload = await cryptoManager.encryptText(
        plainText: 'cbc payload',
        secretKey: key,
        algorithm: SymmetricAlgorithm.aesCbcHmacSha256,
      );
      final decrypted = await cryptoManager.decryptText(
        payload: payload,
        secretKey: key,
        algorithm: SymmetricAlgorithm.aesCbcHmacSha256,
      );
      expect(decrypted, 'cbc payload');

      await expectLater(
        () => aesCbc.encrypt(
          plainText: utf8.encode('x'),
          secretKey: key,
          aad: utf8.encode('aad'),
        ),
        throwsUnsupportedError,
      );
    });
  });

  group('Hashing & HMAC signatures', () {
    test('computes deterministic SHA-256 and SHA-512 hex', () async {
      final sha256Hex = await cryptoManager.hashSha256Hex('abc');
      expect(
        sha256Hex,
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      final sha512Hex = await cryptoManager.hashSha512Hex('abc');
      expect(sha512Hex.length, 128);
    });

    test('signs and verifies HMAC-SHA256', () async {
      final signatureProvider = HmacSha256SignatureProvider(hashing);
      const secret = 'super-secret-signing-key';
      final sig = await signatureProvider.sign(
        payload: 'message',
        secret: secret,
      );
      expect(
        await signatureProvider.verify(
          payload: 'message',
          signature: sig,
          secret: secret,
        ),
        isTrue,
      );
      expect(
        await signatureProvider.verify(
          payload: 'tampered',
          signature: sig,
          secret: secret,
        ),
        isFalse,
      );
    });
  });

  group('RSA-OAEP & ECDH P-256', () {
    test('generates agnostic RSA key pair and encrypts/decrypts', () async {
      const rsa = KeyPairProviderImpl();
      final pair = await rsa.generateRsaKeyPair(bitLength: 1024);
      final cipher = await rsa.encryptRsaOaep(
        plainText: Uint8List.fromList(utf8.encode('secret-key-bytes')),
        publicKey: pair.publicKey,
      );
      final clear = await rsa.decryptRsaOaep(
        cipherText: cipher,
        privateKey: pair.privateKey,
      );
      expect(utf8.decode(clear), 'secret-key-bytes');
    });

    test('derives matching shared secret via ECDH P-256', () async {
      final ecdh = EcdhKeyAgreementProviderImpl();
      final alice = await ecdh.generateKeyPair();
      final bob = await ecdh.generateKeyPair();

      final secretA = await ecdh.deriveSharedSecret(
        localKeyPair: alice,
        remotePublicKeyBytes: bob.publicKeyBytes,
      );
      final secretB = await ecdh.deriveSharedSecret(
        localKeyPair: bob,
        remotePublicKeyBytes: alice.publicKeyBytes,
      );
      expect(secretA, equals(secretB));
    });
  });

  group('JwsGenerator', () {
    test('generates and verifies HS256 token with JwtConfig and expiration',
        () async {
      final clock = FakeClock(initialTime: DateTime.utc(2026, 6, 1, 12));
      final jws = JwsGeneratorImpl(hashing, clock);
      final key = secretKeyProvider.generateSecretKey();
      const config = JwtConfig(
        issuer: 'flutter-core',
        audience: 'api',
        expiration: Duration(minutes: 5),
      );

      final token = await jws.generateHs256(
        payload: <String, dynamic>{'sub': 'user-42'},
        secretKey: key,
        config: config,
      );

      expect(await jws.verifyHs256(token: token, secretKey: key), isTrue);

      // Advance past expiration
      clock.advance(const Duration(minutes: 6));
      expect(await jws.verifyHs256(token: token, secretKey: key), isFalse);
      expect(
        await jws.verifyHs256(
          token: token,
          secretKey: key,
          validateClaims: false,
        ),
        isTrue,
      );
    });

    test('rejects tokens whose header alg is not HS256', () async {
      final clock = FakeClock(initialTime: DateTime.utc(2026, 6, 1, 12));
      final jws = JwsGeneratorImpl(hashing, clock);
      final key = secretKeyProvider.generateSecretKey();

      final badHeader = CryptoEncoder.encodeBase64Url(
        utf8.encode(jsonEncode(<String, dynamic>{'alg': 'none', 'typ': 'JWT'})),
      );
      final payload = CryptoEncoder.encodeBase64Url(
        utf8.encode(jsonEncode(<String, dynamic>{'sub': 'user-42'})),
      );
      final signingInput = '$badHeader.$payload';
      final sig = CryptoEncoder.encodeBase64Url(
        await hashing.hmacSha256(
          data: utf8.encode(signingInput),
          secretKey: key,
        ),
      );
      final forged = '$signingInput.$sig';

      expect(await jws.verifyHs256(token: forged, secretKey: key), isFalse);
    });
  });
}
