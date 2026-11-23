/// Pure key-alias storage contract implemented by the persistence or app layer.
abstract interface class KeystoreManager {
  Future<void> saveKey(String alias, String encodedKey);

  Future<String?> getKey(String alias);

  Future<bool> containsKey(String alias);

  Future<void> deleteKey(String alias);

  Future<void> deleteAll();
}
