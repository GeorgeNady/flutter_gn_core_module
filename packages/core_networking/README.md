# `core_networking` (Pure Dart)

Self-contained, single-responsibility **Pure Dart** networking module owning all HTTP, transport result, SSL pinning, connectivity contract, rate limiting, and response caching concerns.

## Key Components

| Component | Responsibility |
| --- | --- |
| `NetworkConfig`, `UrlsProvider`, `SslConfiguration`, `CertificateProvider` | HTTP config & IO/Web conditional SSL pinning |
| `RestResult<T>`, `RestErrorResult<T, E>`, `CoreResponse<T>`, `ErrorResponse`, `NetworkError` | Sealed transport results & structured error models |
| `ConnectivityMonitor` | Pure connectivity contract (bound in `core_device`) |
| `ApiRateLimiter` | Endpoint cooldown throttling |
| `DioFactory`, `SafeApiCaller`, `ResponseParser`, `GeneralBusinessErrorParser` | Ordered Dio assembly & pluggable parsing |
| `TokenProvider`, `TokenRefresher`, `HeadersProvider` | Pluggable auth, 401 refresh & custom headers |
| Interceptors | Connectivity, Headers, Auth, Queued 401 Refresh (`GlobalErrorSender`), Empty-JSON Stripping, Cache, Cache Invalidation, Redacted Logger |
| `NetworkCachingManager` | Self-contained TTL + tag-based response cache |
| `SafeEnumConverter` | Forward-compatible `json_serializable` enum converter |

## DI Registration

Include `ExternalModule(CoreNetworkingPackageModule)` in your app's `@InjectableInit`.

## Usage Examples

### 1. Assembling `Dio` in Your App's DI Module
```dart
import 'package:core_networking/core_networking.dart';
import 'package:core_presentation/core_presentation.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

class AppHeadersProvider implements HeadersProvider {
  AppHeadersProvider(this._screenNameProvider);
  final ScreenNameProvider _screenNameProvider;

  @override
  Future<Map<String, String>> buildHeaders(RequestOptions options) async => {
        if (_screenNameProvider.getCurrentScreenName() case final name?)
          ApiHeaderKey.screenName: name,
        'X-App-Client': 'flutter',
      };
}

@module
abstract class AppNetworkModule {
  @lazySingleton
  Dio provideDio(
    DioFactory factory,
    ConnectivityMonitor connectivityMonitor,
    LocaleManager localeManager,
    ScreenNameProvider screenNameProvider,
    TokenProvider tokenProvider,
    TokenRefresher tokenRefresher,
    GlobalErrorSender globalErrorSender,
    NetworkCachingManager cachingManager,
  ) {
    return factory.create(
      config: const NetworkConfig(
        baseUrl: 'https://api.example.com/v1',
        environment: EnvironmentType.production,
        enableLogging: false,
      ),
      sslConfiguration: const SslConfiguration(
        enablePinning: true,
        pinnedHosts: ['api.example.com'],
        sha256CertPins: ['<lowercase-hex-sha256-of-der-cert>'],
      ),
      connectivityMonitor: connectivityMonitor,
      localeManager: localeManager,
      headersProvider: AppHeadersProvider(screenNameProvider),
      tokenProvider: tokenProvider,
      tokenRefresher: tokenRefresher,
      globalErrorSender: globalErrorSender,
      cachingManager: cachingManager,
      stripEmptyJsonByDefault: true,
    );
  }
}
```

### 2. Calling Endpoints Safely (`SafeApiCaller` — Works with Dio & Retrofit)
```dart
class ProductRemoteDataSource {
  ProductRemoteDataSource(this._dio, this._caller);

  final Dio _dio;
  final SafeApiCaller _caller;

  Future<RestResult<ProductDto>> getProduct(String id) {
    return _caller.call(() async {
      final response = await _dio.get<Map<String, dynamic>>(
        '/products/$id',
        options: Options(
          extra: {
            NetworkRequestExtras.cachePolicy: const NetworkCachePolicy(
              ttl: Duration(minutes: 5),
              tags: ['products'],
            ),
          },
        ),
      );
      return ProductDto.fromJson(response.data!);
    });
  }

  Future<RestResult<void>> updateProduct(String id, Map<String, dynamic> body) {
    return _caller.call(() async {
      await _dio.put<void>(
        '/products/$id',
        data: body,
        options: Options(
          extra: {
            // Automatically invalidates all GET responses tagged with 'products'
            NetworkRequestExtras.invalidateCacheTags: const ['products'],
          },
        ),
      );
    });
  }
}
```

### 3. Skipping Auth on Public Endpoints & Rate Limiting
```dart
// Public endpoint (no Authorization header)
await dio.post<dynamic>(
  '/auth/login',
  data: credentials,
  options: Options(extra: {NetworkRequestExtras.skipAuth: true}),
);

// Avoid redundant background polling within a 30s window
final rateLimiter = sl<ApiRateLimiter>();
if (rateLimiter.shouldFetch('dashboard_summary', const Duration(seconds: 30))) {
  await fetchSummary();
}
```

### 4. Custom Backend Business Error Mapping (`GeneralBusinessErrorParser`)
```dart
class AppGeneralBusinessErrorParser implements GeneralBusinessErrorParser {
  @override
  GeneralNetworkError? parse(ErrorResponse errorResponse) {
    if (errorResponse.errorCode == 'CLOCK_SKEW') {
      return const GeneralNetworkError(
        GeneralNetworkErrorType.wrongClockSettings,
      );
    }
    return null;
  }
}
```

### 5. Forward-Compatible Enum Serialization (`SafeEnumConverter`)
```dart
enum OrderStatus { pending, shipped, delivered, unknown }

class OrderStatusConverter extends SafeEnumConverter<OrderStatus> {
  const OrderStatusConverter()
      : super(
          values: OrderStatus.values,
          unknownValue: OrderStatus.unknown,
        );
}
```
