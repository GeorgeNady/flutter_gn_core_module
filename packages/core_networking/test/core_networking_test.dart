import 'dart:async';

import 'package:core_configurations/core_configurations.dart';
import 'package:core_networking/core_networking.dart';
import 'package:core_persistence/core_persistence.dart';
import 'package:core_screen_name_provider/core_screen_name_provider.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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

class _FakeTokenRefresher implements TokenRefresher {
  int calls = 0;

  @override
  Future<String?> refreshToken() async {
    calls++;
    return 'fresh-token-$calls';
  }
}

void main() {
  group('core_networking', () {
    test('ConnectivityInterceptor short-circuits when offline', () async {
      final connectivity = _FakeConnectivity(online: false);
      final dio = const DioFactory().create(
        config: const NetworkConfig(baseUrl: 'https://api.example.test'),
        connectivityMonitor: connectivity,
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

    test('HeadersInterceptor injects Accept-Language and Screen-Name', () async {
      final screenProvider = ScreenNameProviderImpl()
        ..setScreenName('ProfileScreen');
      final localeManager = LocaleManagerImpl()..setLanguage(Language.arabic);

      Map<String, dynamic>? capturedHeaders;
      final dio = const DioFactory().create(
        config: const NetworkConfig(baseUrl: 'https://api.example.test'),
        screenNameProvider: screenProvider,
        localeManager: localeManager,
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

      await screenProvider.dispose();
      await localeManager.dispose();
    });

    test('RefreshInterceptor refreshes on 401 and retries request once', () async {
      final refresher = _FakeTokenRefresher();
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
        expect(options.headers[ApiHeaderKey.authorization], 'Bearer fresh-token-1');
        return ResponseBody.fromString('{"value":99}', 200, headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        });
      });

      final response = await dio.get<Map<String, dynamic>>('/secure');
      expect(attempts, 2);
      expect(refresher.calls, 1);
      expect(response.data?['value'], 99);
    });

    test('NetworkCachingManager stores and invalidates by tag', () async {
      final cache = NetworkCachingManagerImpl(
        InMemoryCachingManagerImpl(const TimeUtilsProviderImpl()),
      );
      await cache.put(
        cacheKey: 'k1',
        data: <String, dynamic>{'id': 1},
        ttl: const Duration(minutes: 5),
        tags: const ['users'],
      );
      expect(await cache.get('k1'), <String, dynamic>{'id': 1});

      await cache.invalidateTags(const ['users']);
      expect(await cache.get('k1'), isNull);
    });
  });
}
