import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Secure key-alias storage contract (Flutter equivalent of Android KeystoreManager).
abstract interface class KeystoreManager {
  Future<void> saveKey(String alias, String encodedKey);

  Future<String?> getKey(String alias);

  Future<bool> containsKey(String alias);

  Future<void> deleteKey(String alias);

  Future<void> deleteAll();
}

@LazySingleton(as: KeystoreManager)
class SecureKeystoreManagerImpl implements KeystoreManager {
  const SecureKeystoreManagerImpl(
    @Named('core_crypto_secure_storage') this._storage,
  );

  final FlutterSecureStorage _storage;

  static const _prefix = 'core_keystore_';

  String _scopedKey(String alias) => '$_prefix$alias';

  @override
  Future<void> saveKey(String alias, String encodedKey) =>
      _storage.write(key: _scopedKey(alias), value: encodedKey);

  @override
  Future<String?> getKey(String alias) =>
      _storage.read(key: _scopedKey(alias));

  @override
  Future<bool> containsKey(String alias) =>
      _storage.containsKey(key: _scopedKey(alias));

  @override
  Future<void> deleteKey(String alias) =>
      _storage.delete(key: _scopedKey(alias));

  @override
  Future<void> deleteAll() async {
    final all = await _storage.readAll();
    for (final key in all.keys) {
      if (key.startsWith(_prefix)) {
        await _storage.delete(key: key);
      }
    }
  }
}
