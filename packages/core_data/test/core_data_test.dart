import 'package:core_data/core_data.dart';
import 'package:core_domain/core_domain.dart';
import 'package:core_networking/core_networking.dart';
import 'package:test/test.dart';

class _SampleRepository extends BaseRepository {
  const _SampleRepository();

  Future<CoreResult<int>> fetchLength(
    Future<RestResult<String>> Function() remote, {
    Future<void> Function(int)? saveLocal,
  }) =>
      executeRemote<String, int>(
        remoteCall: remote,
        mapper: (s) => s.length,
        saveLocal: saveLocal,
      );

  Future<CoreResult<String>> readLocal(Future<String?> Function() local) =>
      executeLocal<String>(localCall: local);

  Stream<CoreResult<String>> watchOfflineFirst({
    required Future<String?> Function() loadLocal,
    required Future<RestResult<String>> Function() fetchRemote,
    required Future<void> Function(String) saveLocal,
    bool Function(String)? shouldFetch,
  }) =>
      executeOfflineFirst<String, String>(
        loadLocal: loadLocal,
        fetchRemote: fetchRemote,
        mapper: (s) => s,
        saveLocal: saveLocal,
        shouldFetch: shouldFetch,
      );
}

void main() {
  const mapper = DefaultNetworkErrorToFailureMapper();
  const repo = _SampleRepository();

  group('DefaultNetworkErrorToFailureMapper', () {
    test('maps standard HTTP and transport errors to CoreFailure subtypes', () {
      expect(
        mapper.map(const NoInternetNetworkError()),
        isA<NoInternetFailure>(),
      );
      expect(mapper.map(const TimeoutNetworkError()), isA<TimeoutFailure>());
      expect(
        mapper.map(const CancelledNetworkError()),
        isA<CancelledFailure>(),
      );
      expect(
        mapper.map(const ServerNetworkError(statusCode: 503)),
        isA<ServerFailure>(),
      );
      expect(
        mapper.map(const ClientNetworkError(statusCode: 401)),
        isA<UnauthorizedFailure>(),
      );
      expect(
        mapper.map(const ClientNetworkError(statusCode: 403)),
        isA<ForbiddenFailure>(),
      );
      expect(
        mapper.map(const ClientNetworkError(statusCode: 404)),
        isA<NotFoundFailure>(),
      );
      expect(
        mapper.map(
          const ClientNetworkError(
            statusCode: 422,
            fieldErrors: <String, String>{'email': 'Invalid'},
          ),
        ),
        isA<ValidationFailure>(),
      );
    });
  });

  group('BaseRepository', () {
    test('executeRemote maps success and saves local cache', () async {
      int? saved;
      final result = await repo.fetchLength(
        () async => const RestResultSuccess<String>(value: 'hello'),
        saveLocal: (v) async => saved = v,
      );
      expect(result, const CoreSuccess<int>(5));
      expect(saved, 5);
    });

    test('executeRemote maps network error into CoreError', () async {
      final result = await repo.fetchLength(
        () async => const RestResultFailure<String>(
          error: ClientNetworkError(statusCode: 401, message: 'Expired'),
          statusCode: 401,
        ),
      );
      expect(result.failureOrNull, isA<UnauthorizedFailure>());
    });

    test('executeLocal returns CacheFailure when local value is null',
        () async {
      final result = await repo.readLocal(() async => null);
      expect(result.failureOrNull, isA<CacheFailure>());
    });

    test('executeOfflineFirst skips null cache and emits fresh remote value',
        () async {
      String? stored;
      final emissions = await repo
          .watchOfflineFirst(
            loadLocal: () async => stored,
            fetchRemote: () async =>
                const RestResultSuccess<String>(value: 'fresh'),
            saveLocal: (v) async => stored = v,
          )
          .toList();

      expect(emissions, [const CoreSuccess<String>('fresh')]);
      expect(stored, 'fresh');
    });

    test('executeOfflineFirst emits cached value then fresh remote value',
        () async {
      String? stored = 'stale';
      final emissions = await repo
          .watchOfflineFirst(
            loadLocal: () async => stored,
            fetchRemote: () async =>
                const RestResultSuccess<String>(value: 'updated'),
            saveLocal: (v) async => stored = v,
          )
          .toList();

      expect(
        emissions,
        [
          const CoreSuccess<String>('stale'),
          const CoreSuccess<String>('updated'),
        ],
      );
      expect(stored, 'updated');
    });
  });
}
