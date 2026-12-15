import 'dart:typed_data';

import 'package:core_networking/core_networking.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:core_utilities/testing.dart';
import 'package:dio/dio.dart';
import 'package:test/test.dart';

class _TestHeadersProvider implements HeadersProvider {
  @override
  Future<Map<String, String>> buildHeaders(RequestOptions options) async =>
      const <String, String>{'X-Custom-App': 'demo'};
}

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this._onFetch);

  final Future<ResponseBody> Function(RequestOptions options) _onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      _onFetch(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  const errorParser = DefaultErrorResponseParser();
  const responseParser = DefaultResponseParser(errorParser);
  const caller = SafeApiCallerImpl(responseParser);

  group('DefaultResponseParser', () {
    test('classifies 5xx as ServerNetworkError (not unknown)', () {
      final result = responseParser.parseFailure<String>(
        DioException(
          requestOptions: RequestOptions(path: '/users'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/users'),
            statusCode: 500,
            data: <String, dynamic>{'message': 'Internal explosion'},
          ),
        ),
      );
      expect(result.statusCode, 500);
      expect(result.error, isA<ServerNetworkError>());
      expect(result.error.message, 'Internal explosion');
    });

    test('classifies 4xx with errorCode as BusinessNetworkError', () {
      final result = responseParser.parseFailure<String>(
        DioException(
          requestOptions: RequestOptions(path: '/orders'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/orders'),
            statusCode: 422,
            data: <String, dynamic>{
              'errorCode': 'OUT_OF_STOCK',
              'message': 'Item is out of stock',
              'errors': <String, dynamic>{
                'quantity': ['Exceeds available stock'],
              },
            },
          ),
        ),
      );
      expect(result.error, isA<BusinessNetworkError>());
      final business = result.error as BusinessNetworkError;
      expect(business.code, 'OUT_OF_STOCK');
      expect(business.fieldErrors['quantity'], 'Exceeds available stock');
    });

    test('classifies 404 without errorCode as ClientNetworkError', () {
      final result = responseParser.parseFailure<String>(
        DioException(
          requestOptions: RequestOptions(path: '/missing'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/missing'),
            statusCode: 404,
            data: <String, dynamic>{'message': 'Not found'},
          ),
        ),
      );
      expect(result.error, isA<ClientNetworkError>());
      expect((result.error as ClientNetworkError).statusCode, 404);
    });

    test('classifies timeout, ssl, cancel, connection, and format errors', () {
      final opts = RequestOptions(path: '/test');
      expect(
        responseParser
            .parseFailure<void>(
              DioException(
                requestOptions: opts,
                type: DioExceptionType.receiveTimeout,
              ),
            )
            .error,
        isA<TimeoutNetworkError>(),
      );
      expect(
        responseParser
            .parseFailure<void>(
              DioException(
                requestOptions: opts,
                type: DioExceptionType.badCertificate,
              ),
            )
            .error,
        isA<SslNetworkError>(),
      );
      expect(
        responseParser
            .parseFailure<void>(
              DioException(
                requestOptions: opts,
                type: DioExceptionType.cancel,
              ),
            )
            .error,
        isA<CancelledNetworkError>(),
      );
      expect(
        responseParser
            .parseFailure<void>(
              DioException(
                requestOptions: opts,
                type: DioExceptionType.connectionError,
              ),
            )
            .error,
        isA<NoInternetNetworkError>(),
      );
      expect(
        responseParser.parseFailure<void>(const FormatException('bad')).error,
        isA<SerializationNetworkError>(),
      );
    });
  });

  group('SafeApiCaller', () {
    test('callResponse preserves actual HTTP status code and headers', () async {
      final result = await caller.callResponse<String>(
        () async => Response<String>(
          requestOptions: RequestOptions(path: '/items'),
          statusCode: 201,
          data: 'created',
          headers: Headers.fromMap(const <String, List<String>>{
            'x-request-id': <String>['req-1'],
          }),
        ),
      );
      expect(result, isA<RestResultSuccess<String>>());
      final success = result as RestResultSuccess<String>;
      expect(success.code, 201);
      expect(success.value, 'created');
      expect(success.headers['x-request-id'], ['req-1']);
    });
  });

  group('DioFactory & Interceptors', () {
    test('wires connectivity short-circuit, headers, cache, and retry', () async {
      final connectivity = FakeConnectivityMonitor(
        initialStatus: ConnectionStatus.none,
      );
      final dio = const DioFactory().create(
        config: const NetworkConfig(
          baseUrl: 'https://api.example.com',
          enableLogging: true,
        ),
        connectivityMonitor: connectivity,
        languageCodeProvider: () => 'ar',
        headersProvider: _TestHeadersProvider(),
        cacheOptions: CacheOptions(store: MemCacheStore()),
        retryConfig: const RetryConfig(retries: 1, retryDelays: [Duration.zero]),
      );

      final offlineResult = await caller.callResponse<dynamic>(
        () => dio.get<dynamic>('/ping'),
      );
      expect(offlineResult.errorOrNull, isA<NoInternetNetworkError>());

      connectivity.setStatus(ConnectionStatus.wifi);
      Map<String, dynamic>? capturedHeaders;
      dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
        capturedHeaders = Map<String, dynamic>.of(options.headers);
        return ResponseBody.fromString(
          '{"ok":true}',
          200,
          headers: const <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      final onlineResult = await caller.callResponse<dynamic>(
        () => dio.get<dynamic>('/ping'),
      );
      expect(onlineResult.isSuccess, isTrue);
      expect(capturedHeaders?[ApiHeaderKey.acceptLanguage], 'ar');
      expect(capturedHeaders?['X-Custom-App'], 'demo');
    });

    test('SslConfiguration equality includes trustedCertificates', () {
      final a = SslConfiguration(
        trustedCertificates: [Uint8List.fromList([1, 2, 3])],
      );
      final b = SslConfiguration(
        trustedCertificates: [Uint8List.fromList([4, 5, 6])],
      );
      expect(a, isNot(equals(b)));
    });
  });
}
