import 'package:core_domain/core_domain.dart';
import 'package:core_networking/core_networking.dart';
import 'package:test/test.dart';

class _TestRepository extends BaseRepository {
  const _TestRepository();
}

class _SampleUseCase extends CoreResultUseCase<NoParams, String> {
  const _SampleUseCase(this.result);
  final RestResult<String> result;

  @override
  Future<CoreResult<String>> execute(NoParams input) async => switch (result) {
        final RestResultSuccess<String> s => handleSuccess(s),
        final RestResultFailure<String> f => handleFailure(f),
      };
}

void main() {
  group('BaseRepository', () {
    const repo = _TestRepository();

    test('execute maps remote data and saves to local cache', () async {
      String? saved;
      final result = await repo.execute<String, int>(
        fetchFromRemote: () async =>
            const RestResultSuccess<int>(code: 200, value: 42),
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
      );

      expect(attempts, 3);
      expect((result as RestResultSuccess<String>).value, 'ok');
    });

    test('executeOfflineFirst emits local then fresh remote and respects showDataOnFailure',
        () async {
      String? cached = 'cached-v1';
      final emissions = await repo
          .executeOfflineFirst<String, String>(
            fetchFromLocal: () async => cached,
            fetchFromRemote: () async =>
                const RestResultSuccess<String>(value: 'remote-v2'),
            saveDomainData: (d) async => cached = d,
          )
          .toList();

      expect(emissions.length, 2);
      expect((emissions[0] as RestResultSuccess<String>).value, 'cached-v1');
      expect((emissions[1] as RestResultSuccess<String>).value, 'remote-v2');

      final offlineEmissions = await repo
          .executeOfflineFirst<String, String>(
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

      expect(offlineEmissions.length, 1);
    });
  });

  group('CoreResultUseCase & PagingState', () {
    test('dispatches RestResultSuccess and RestResultFailure into CoreResult',
        () async {
      const okUseCase = _SampleUseCase(
        RestResultSuccess<String>(code: 200, value: 'data'),
      );
      expect(
        await okUseCase(const NoParams()),
        const CoreSuccess<String>(code: 200, data: 'data'),
      );

      final unauthUseCase = _SampleUseCase(
        RestResultFailure<String>(
          errorType: const NetworkConnectionError(
            NetworkConnectionErrorType.unauthorized,
          ),
          errorReason: 'Unauthorized',
          exception: Exception('401'),
        ),
      );
      expect(
        await unauthUseCase(const NoParams()),
        isA<CoreUnauthorizedFailure<String>>(),
      );
    });

    test('PagingState.appendPage appends items and updates hasReachedEnd', () {
      const initial = PagingState<int, String>();
      final page1 = initial.appendPage(
        const PaginatedResult<int, String>(items: ['a', 'b'], nextKey: 2),
      );
      expect(page1.items, ['a', 'b']);
      expect(page1.nextKey, 2);
      expect(page1.hasReachedEnd, isFalse);

      final page2 = page1.appendPage(
        const PaginatedResult<int, String>(items: ['c']),
      );
      expect(page2.items, ['a', 'b', 'c']);
      expect(page2.hasReachedEnd, isTrue);
    });
  });
}
