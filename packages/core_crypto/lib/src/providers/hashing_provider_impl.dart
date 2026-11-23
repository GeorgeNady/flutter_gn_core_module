import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as crypto;
import 'package:injectable/injectable.dart';

import 'hashing_provider.dart';

@LazySingleton(as: HashingProvider)
class HashingProviderImpl implements HashingProvider {
  HashingProviderImpl();

  final _sha256 = crypto.Sha256();
  final _sha512 = crypto.Sha512();
  final _hmacSha256 = crypto.Hmac.sha256();

  @override
  Future<Uint8List> sha256(List<int> data) async {
    final hash = await _sha256.hash(data);
    return Uint8List.fromList(hash.bytes);
  }

  @override
  Future<Uint8List> sha512(List<int> data) async {
    final hash = await _sha512.hash(data);
    return Uint8List.fromList(hash.bytes);
  }

  @override
  Future<Uint8List> hmacSha256({
    required List<int> data,
    required List<int> secretKey,
  }) async {
    final mac = await _hmacSha256.calculateMac(
      data,
      secretKey: crypto.SecretKey(secretKey),
    );
    return Uint8List.fromList(mac.bytes);
  }
}
