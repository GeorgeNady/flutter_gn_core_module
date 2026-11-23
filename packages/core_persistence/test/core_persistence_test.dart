import 'package:core_persistence/core_persistence.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_test/flutter_test.dart';

class _ManualClock extends TimeUtilsProviderImpl {
  _ManualClock(this.epochMs);
  int epochMs;

  @override
  int currentEpochMillis() => epochMs;
}

void main() {
  group('InMemoryCachingManagerImpl', () {
    test('stores values and expires entries after TTL', () async {
      final clock = _ManualClock(1000);
      final cache = InMemoryCachingManagerImpl(clock);
      const key = CacheKey('profile');

      await cache.set(key, 'Alice', ttl: const Duration(milliseconds: 500));
      expect(await cache.get(key), 'Alice');
      expect(await cache.containsKey(key), isTrue);

      clock.epochMs = 1500;
      expect(await cache.get(key), isNull);
      expect(await cache.containsKey(key), isFalse);
      expect(await cache.getOrDefault(key, 'fallback'), 'fallback');
    });
  });
}
