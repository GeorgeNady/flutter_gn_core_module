import 'package:core_utilities/core_utilities.dart';
import 'package:core_utilities/testing.dart';
import 'package:test/test.dart';

enum _SampleEnum { alpha, beta }

class _IntToStringMapper implements BaseMapper<int, String> {
  const _IntToStringMapper();

  @override
  String map(int input) => '#$input';
}

void main() {
  group('Clock & FakeClock', () {
    test('SystemClock returns valid timestamps', () {
      const clock = SystemClock();
      expect(clock.nowUtc().isUtc, isTrue);
      expect(clock.currentEpochMillis(), greaterThan(0));
    });

    test('FakeClock advances deterministically', () {
      final clock = FakeClock(initialTime: DateTime.utc(2026, 6, 1));
      clock.advance(const Duration(minutes: 5));
      expect(clock.nowUtc(), DateTime.utc(2026, 6, 1, 0, 5));
    });
  });

  group('SecureRandomProvider', () {
    test('generates bytes and enforces input guards', () {
      final random = SecureRandomProviderImpl();
      expect(random.nextBytes(16).length, 16);
      expect(random.nextBytes(0), isEmpty);
      expect(() => random.nextBytes(-1), throwsRangeError);
      expect(() => random.nextInt(0), throwsRangeError);
    });
  });

  group('BaseMapper', () {
    test('maps single items and lists', () {
      const mapper = _IntToStringMapper();
      expect(mapper.map(7), '#7');
      expect(mapper.mapList([1, 2, 3]), ['#1', '#2', '#3']);
    });
  });

  group('Extensions', () {
    test('CoreDateTimeX preserves UTC on startOfDay and endOfDay', () {
      final utc = DateTime.utc(2026, 5, 10, 14, 30);
      expect(utc.startOfDay, DateTime.utc(2026, 5, 10));
      expect(utc.startOfDay.isUtc, isTrue);
      expect(
        utc.endOfDay,
        DateTime.utc(2026, 5, 10, 23, 59, 59, 999, 999),
      );
      expect(utc.endOfDay.isUtc, isTrue);

      final local = DateTime(2026, 5, 10, 14, 30);
      expect(local.startOfDay.isUtc, isFalse);
      expect(local.isSameCalendarDay(DateTime(2026, 5, 10, 23, 59)), isTrue);
    });

    test('String, Duration, Num, and Enum extensions behave correctly', () {
      expect('  '.isBlank, isTrue);
      expect('hello'.capitalized, 'Hello');
      expect('1234567890'.mask(), '12******90');
      const String? empty = null;
      expect(empty.isNullOrBlank, isTrue);
      expect(const Duration(seconds: 75).toMmSs(), '01:15');
      expect(5.isBetween(1, 5), isTrue);
      expect(5.isBetween(1, 5, inclusive: false), isFalse);
      expect(_SampleEnum.values.byNameIgnoreCaseOrNull('BETA'), _SampleEnum.beta);
      expect(_SampleEnum.values.byNameIgnoreCaseOrNull('missing'), isNull);
    });
  });
}
