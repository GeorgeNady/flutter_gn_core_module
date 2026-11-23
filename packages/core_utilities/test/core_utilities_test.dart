import 'dart:typed_data';

import 'package:core_utilities/core_utilities.dart';
import 'package:test/test.dart';

void main() {
  group('ConfigurationManagerImpl', () {
    test('stores, reads, defaults, and removes typed keys', () {
      final manager = ConfigurationManagerImpl();
      const timeoutKey = ConfigurationKey('timeout_seconds');
      const flagKey = ConfigurationKey('feature_x');

      expect(manager.get<int>(timeoutKey), isNull);
      expect(manager.getOrDefault<int>(timeoutKey, 30), 30);

      manager.set<int>(timeoutKey, 45);
      manager.set<bool>(flagKey, true);

      expect(manager.get<int>(timeoutKey), 45);
      expect(manager.get<bool>(flagKey), isTrue);
      expect(manager.contains(timeoutKey), isTrue);

      manager.remove(timeoutKey);
      expect(manager.contains(timeoutKey), isFalse);
    });
  });

  group('LocaleManagerImpl', () {
    test('updates language, RTL flag, and emits changes', () async {
      final locale = LocaleManagerImpl();
      final future = locale.languageStream.first;

      expect(locale.languageCode, 'en');
      expect(locale.isRtl, isFalse);

      locale.setLanguage(Language.arabic);
      expect(await future, Language.arabic);
      expect(locale.isRtl, isTrue);

      await locale.dispose();
    });
  });

  group('GlobalErrorBus & Extensions', () {
    test('GlobalErrorBus broadcasts events to receivers', () async {
      final bus = GlobalErrorBus();
      final future = bus.errors.first;
      const event = GlobalErrorEvent(code: 'SESSION_EXPIRED');
      bus.emitError(event);
      expect(await future, event);
      await bus.dispose();
    });

    test('hex, mask, and duration extensions work accurately', () {
      final bytes = Uint8List.fromList([0xde, 0xad, 0xbe, 0xef]);
      expect(bytes.toHexString(), 'deadbeef');
      expect('deadbeef'.hexToBytes(), bytes);
      expect('12345678'.mask(), '12****78');
      expect(const Duration(minutes: 2, seconds: 5).toMmSs(), '02:05');
    });
  });
}
