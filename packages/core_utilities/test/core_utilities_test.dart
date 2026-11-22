import 'dart:typed_data';

import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestRepository extends BaseRepository {
  const _TestRepository();
}

void main() {
  group('BaseRepository', () {
    const repo = _TestRepository();

    test('execute maps remote data and saves to local cache', () async {
      String? saved;
      final result = await repo.execute<String, int>(
        fetchFromRemote: () async => const RestResultSuccess<int>(
          code: 200,
          value: 42,
        ),
        mapRemoteToDomain: (remote) => 'item-$remote',
        saveDomainData: (domain) async => saved = domain,
      );

      expect(result, isA<RestResultSuccess<String>>());
      expect((result as RestResultSuccess<String>).value, 'item-42');
      expect(saved, 'item-42');
    });

    test('executeWithRetry succeeds on subsequent attempt', () async {
      var attempts = 0;
      final result = await repo.executeWithRetry<String, String>(
        maxRetries: 3,
        retryDelay: const Duration(milliseconds: 5),
        fetchFromRemote: () async {
          attempts++;
          if (attempts < 3) {
            return RestResultFailure<String>(
              errorType: const NetworkConnectionError(
                NetworkConnectionErrorType.gatewayTimeout,
              ),
              errorReason: 'timeout',
              exception: Exception('timeout'),
            );
          }
          return const RestResultSuccess<String>(value: 'ok');
        },
        mapRemoteToDomain: (r) => r,
      );

      expect(attempts, 3);
      expect((result as RestResultSuccess<String>).value, 'ok');
    });

    test('executeOfflineFirstFlow emits local then fresh remote', () async {
      String? cached = 'cached-v1';
      final emissions = await repo
          .executeOfflineFirstFlow<String, String>(
            fetchFromLocal: () async => cached,
            fetchFromRemote: () async =>
                const RestResultSuccess<String>(value: 'remote-v2'),
            mapRemoteToDomain: (r) => r,
            saveDomainData: (d) async => cached = d,
          )
          .toList();

      expect(emissions.length, 2);
      expect((emissions[0] as RestResultSuccess<String>).value, 'cached-v1');
      expect((emissions[1] as RestResultSuccess<String>).value, 'remote-v2');
    });

    test('executeOfflineFirstFlow suppresses failure when showDataOnFailure is true and cache exists',
        () async {
      final emissions = await repo
          .executeOfflineFirstFlow<String, String>(
            fetchFromLocal: () async => 'cached-v1',
            fetchFromRemote: () async => RestResultFailure<String>(
              errorType: const NetworkConnectionError(
                NetworkConnectionErrorType.noInternetConnection,
              ),
              errorReason: 'offline',
              exception: Exception('offline'),
            ),
            saveDomainData: (_) async {},
            showDataOnFailure: true,
          )
          .toList();

      expect(emissions.length, 1);
      expect((emissions.first as RestResultSuccess<String>).value, 'cached-v1');
    });
  });

  group('EmptyJsonValueStripper', () {
    test('strips empty strings recursively while keeping valid values', () {
      const stripper = EmptyJsonValueStripper();
      final cleaned = stripper.strip(<String, dynamic>{
        'name': 'Alice',
        'empty': '',
        'nested': <String, dynamic>{'keep': 1, 'drop': ''},
        'list': <dynamic>['a', '', 'b'],
      });

      expect(cleaned, <String, dynamic>{
        'name': 'Alice',
        'nested': <String, dynamic>{'keep': 1},
        'list': <dynamic>['a', 'b'],
      });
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

    test('hex & string extensions work accurately', () {
      final bytes = Uint8List.fromList([0xde, 0xad, 0xbe, 0xef]);
      expect(bytes.toHexString(), 'deadbeef');
      expect('deadbeef'.hexToBytes(), bytes);
      expect('12345678'.mask(), '12****78');
      expect(const Duration(minutes: 2, seconds: 5).toMmSs(), '02:05');
    });
  });
}
