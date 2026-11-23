import 'package:core_networking/core_networking.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';
import 'package:test/test.dart';

class _FakeConnectivity implements ConnectivityMonitor {
  _FakeConnectivity({required this.online});
  bool online;

  @override
  Future<ConnectionStatus> getCurrentStatus() async =>
      online ? ConnectionStatus.wifi : ConnectionStatus.none;

  @override
  Future<bool> get isConnected async => online;

  @override
  Stream<ConnectionStatus> get onStatusChanged => const Stream.empty();
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);
  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

class _CustomHeadersProvider implements HeadersProvider {
  @override
  Future<Map<String, String>> buildHeaders(RequestOptions options) async =>
      <String, String>{ApiHeaderKey.screenName: 'ProfileScreen'};
}

class _FakeTokenRefresher implements TokenRefresher {
  _FakeTokenRefresher({this.nextToken});
  final String? nextToken;
  int calls = 0;

  @override
  Future<String?> refreshToken() async {
    calls++;
    return nextToken;
  }
}

class _ManualClock extends TimeUtilsProviderImpl {
  _ManualClock(this.epochMs);
  int epochMs;

  @override
  int currentEpochMillis() => epochMs;
}

void main() {
  group('core_networking', () {
    test('ConnectivityInterceptor short-circuits when offline', () async {
      final dio = const DioFactory().create(
        config: const NetworkConfig(baseUrl: 'https://api.example.test'),
        connectivityMonitor: _FakeConnectivity(online: false),
      );
      const caller = SafeApiCallerImpl(
        DefaultResponseParser(DefaultGeneralBusinessErrorParser()),
      );

      final result = await caller.call(() => dio.get<dynamic>('/ping'));
      expect(result, isA<RestResultFailure<dynamic>>());
      final failure = result as RestResultFailure<dynamic>;
      expect(
        failure.errorType,
        const NetworkConnectionError(
          NetworkConnectionErrorType.noInternetConnection,
        ),
      );
    });

    test('HeadersInterceptor injects Accept-Language and pluggable HeadersProvider',
        () async {
      final localeManager = LocaleManagerImpl()..setLanguage(Language.arabic);
      Map<String, dynamic>? capturedHeaders;

      final dio = const DioFactory().create(
        config: const NetworkConfig(baseUrl: 'https://api.example.test'),
        localeManager: localeManager,
        headersProvider: _CustomHeadersProvider(),
      );
      dio.httpClientAdapter = _StubAdapter((options) async {
        capturedHeaders = options.headers;
        return ResponseBody.fromString('{"ok":true}', 200, headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        });
      });

      await dio.get<dynamic>('/profile');
      expect(capturedHeaders?[ApiHeaderKey.screenName], 'ProfileScreen');
      expect(capturedHeaders?[ApiHeaderKey.acceptLanguage], 'ar');
      await localeManager.dispose();
    });

    test('RefreshInterceptor refreshes on 401 and retries request once',
        () async {
      final refresher = _FakeTokenRefresher(nextToken: 'fresh-token-1');
      var attempts = 0;
      final dio = const DioFactory().create(
        config: const NetworkConfig(baseUrl: 'https://api.example.test'),
        tokenRefresher: refresher,
      );
      dio.httpClientAdapter = _StubAdapter((options) async {
        attempts++;
        if (attempts == 1) {
          return ResponseBody.fromString('{"message":"expired"}', 401, headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          });
        }
        expect(
          options.headers[ApiHeaderKey.authorization],
          'Bearer fresh-token-1',
        );
        return ResponseBody.fromString('{"value":99}', 200, headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        });
      });

      final response = await dio.get<Map<String, dynamic>>('/secure');
      expect(attempts, 2);
      expect(refresher.calls, 1);
      expect(response.data?['value'], 99);
    });

    test('RefreshInterceptor broadcasts sessionExpired via GlobalErrorSender on failure',
        () async {
      final bus = GlobalErrorBus();
      final eventFuture = bus.errors.first;

      final dio = const DioFactory().create(
        config: const NetworkConfig(baseUrl: 'https://api.example.test'),
        tokenRefresher: _FakeTokenRefresher(nextToken: null),
        globalErrorSender: bus,
      );
      dio.httpClientAdapter = _StubAdapter(
        (_) async => ResponseBody.fromString('{"message":"expired"}', 401),
      );

      await expectLater(
        () => dio.get<dynamic>('/secure'),
        throwsA(isA<DioException>()),
      );

      final event = await eventFuture;
      expect(event.code, NetworkGlobalErrorCodes.sessionExpired);
      await bus.dispose();
    });

    test('NetworkCachingManager expires entries by TTL and invalidates by tag',
        () async {
      final clock = _ManualClock(1000);
      final cache = NetworkCachingManagerImpl(clock);

      await cache.put(
        cacheKey: 'k1',
        data: <String, dynamic>{'id': 1},
        ttl: const Duration(milliseconds: 500),
        tags: const ['users'],
      );
      expect(await cache.get('k1'), <String, dynamic>{'id': 1});

      clock.epochMs = 1600;
      expect(await cache.get('k1'), isNull);

      await cache.put(
        cacheKey: 'k2',
        data: <String, dynamic>{'id': 2},
        ttl: const Duration(minutes: 5),
        tags: const ['users'],
      );
      await cache.invalidateTags(const ['users']);
      expect(await cache.get('k2'), isNull);
    });

    test('ApiRateLimiterImpl throttles within cooldown window', () {
      final clock = _ManualClock(10000);
      final limiter = ApiRateLimiterImpl(clock);

      expect(limiter.shouldFetch('/users', const Duration(seconds: 10)), isTrue);
      expect(limiter.shouldFetch('/users', const Duration(seconds: 10)), isFalse);

      clock.epochMs += 10000;
      expect(limiter.shouldFetch('/users', const Duration(seconds: 10)), isTrue);
    });

    test('EmptyJsonValueStripper cleans nested empty strings', () {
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
}
