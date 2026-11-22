import 'package:core_configurations/core_configurations.dart';
import 'package:flutter_test/flutter_test.dart';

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

  group('HmacSha256SignatureProvider', () {
    test('signs deterministically and verifies signatures', () {
      const signer = HmacSha256SignatureProvider();
      final sig1 = signer.sign(payload: 'hello-world', secret: 'top-secret');
      final sig2 = signer.sign(payload: 'hello-world', secret: 'top-secret');

      expect(sig1, sig2);
      expect(
        signer.verify(
          payload: 'hello-world',
          secret: 'top-secret',
          signature: sig1,
        ),
        isTrue,
      );
      expect(
        signer.verify(
          payload: 'tampered',
          secret: 'top-secret',
          signature: sig1,
        ),
        isFalse,
      );
    });
  });
}
