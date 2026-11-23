import 'package:dio/dio.dart';

import '../caching/network_cache_policy.dart';
import '../caching/network_caching_manager.dart';
import '../caching/network_caching_manager_impl.dart';
import '../enums/network_request_extras.dart';

/// Serves and populates cached GET responses when [NetworkCachePolicy] is set on `options.extra`.
class NetworkCacheInterceptor extends Interceptor {
  NetworkCacheInterceptor(this._cacheManager);

  final NetworkCachingManager _cacheManager;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final policy = options.extra[NetworkRequestExtras.cachePolicy];
    if (policy is! NetworkCachePolicy ||
        options.method.toUpperCase() != 'GET' ||
        policy.forceRefresh) {
      handler.next(options);
      return;
    }

    final key = NetworkCachingManagerImpl.buildCacheKey(
      method: options.method,
      uri: options.uri,
    );
    final cached = await _cacheManager.get(key);
    if (cached != null) {
      handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          data: cached,
          statusCode: 200,
        ),
      );
      return;
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final policy =
        response.requestOptions.extra[NetworkRequestExtras.cachePolicy];
    if (policy is NetworkCachePolicy &&
        response.requestOptions.method.toUpperCase() == 'GET' &&
        (response.statusCode ?? 0) >= 200 &&
        (response.statusCode ?? 0) < 300) {
      final key = NetworkCachingManagerImpl.buildCacheKey(
        method: response.requestOptions.method,
        uri: response.requestOptions.uri,
      );
      await _cacheManager.put(
        cacheKey: key,
        data: response.data,
        ttl: policy.ttl,
        tags: policy.tags,
      );
    }
    handler.next(response);
  }
}
