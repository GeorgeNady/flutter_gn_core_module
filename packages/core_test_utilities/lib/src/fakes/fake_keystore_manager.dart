import 'package:core_crypto/core_crypto.dart';

/// In-memory [KeystoreManager] fake for crypto tests.
class FakeKeystoreManager implements KeystoreManager {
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
