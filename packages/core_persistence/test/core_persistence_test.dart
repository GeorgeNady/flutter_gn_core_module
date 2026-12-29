import 'package:core_persistence/core_persistence.dart';
import 'package:core_utilities/testing.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestPersistenceModule extends CorePersistenceModule {}

void main() {
  group('InMemoryCachingManagerImpl', () {
    late FakeClock clock;
    late InMemoryCachingManagerImpl cache;

    setUp(() {
      clock = FakeClock(initialTime: DateTime.utc(2026, 6, 1, 12));
      cache = InMemoryCachingManagerImpl(clock);
    });

    test('stores and retrieves typed values', () async {
      await cache.set(const CacheKey('str'), 'hello');
      await cache.setInt(const CacheKey('int'), 42);
      await cache.setDouble(const CacheKey('dbl'), 3.14);
      await cache.setBool(const CacheKey('bool'), true);
      await cache.setStringList(const CacheKey('list'), <String>['a', 'b']);
      await cache.setJson(
        const CacheKey('json'),
        <String, dynamic>{'v': 'should-not-collide', 'nested': 1},
      );

      expect(await cache.get(const CacheKey('str')), 'hello');
      expect(await cache.getInt(const CacheKey('int')), 42);
      expect(await cache.getDouble(const CacheKey('dbl')), 3.14);
      expect(await cache.getBool(const CacheKey('bool')), isTrue);
      expect(await cache.getStringList(const CacheKey('list')), ['a', 'b']);
      expect(
        await cache.getJson(const CacheKey('json')),
        <String, dynamic>{'v': 'should-not-collide', 'nested': 1},
      );
    });

    test('does not collide when user stores raw JSON containing "v"', () async {
      const rawUserJson = '{"v":"user-value","exp":1}';
      await cache.set(const CacheKey('user_json'), rawUserJson);
      expect(await cache.get(const CacheKey('user_json')), rawUserJson);
    });

    test('evicts entries after TTL elapses', () async {
      const key = CacheKey('session');
      await cache.set(key, 'abc', ttl: const Duration(seconds: 30));
      expect(await cache.get(key), 'abc');

      clock.advance(const Duration(seconds: 31));
      expect(await cache.get(key), isNull);
      expect(await cache.containsKey(key), isFalse);
    });

    test('clear removes owned keys', () async {
      await cache.set(const CacheKey('a'), '1');
      await cache.set(const CacheKey('b'), '2');
      await cache.clear();
      expect(await cache.get(const CacheKey('a')), isNull);
      expect(await cache.get(const CacheKey('b')), isNull);
    });
  });

  group('SecureCachingManagerImpl & CorePersistenceModule', () {
    test(
      'normalizes Android FlutterSecureStorage reset sentinel to null',
      () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{
          '${BaseCachingManager.defaultKeyPrefix}master_key':
              'Data has been reset',
        });
        final clock = FakeClock(initialTime: DateTime.utc(2026, 6, 1, 12));
        final secureCache = SecureCachingManagerImpl(
          const FlutterSecureStorage(),
          clock,
        );

        expect(await secureCache.get(const CacheKey('master_key')), isNull);
      },
    );

    test(
      'CorePersistenceModule binds Apple Keychain storage to this device',
      () {
        final storage = _TestPersistenceModule().secureStorage;
        expect(
          storage.iOptions.toMap()['accessibility'],
          KeychainAccessibility.first_unlock_this_device.name,
        );
        expect(
          storage.mOptions.toMap()['accessibility'],
          KeychainAccessibility.first_unlock_this_device.name,
        );
      },
    );
  });
}
