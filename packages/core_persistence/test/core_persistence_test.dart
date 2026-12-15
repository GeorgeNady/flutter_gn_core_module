import 'package:core_persistence/core_persistence.dart';
import 'package:core_utilities/testing.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
