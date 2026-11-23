import 'package:dio/dio.dart';

import '../caching/network_caching_manager.dart';
import '../enums/network_request_extras.dart';

/// Invalidates tagged cache entries after successful mutating requests.
class CacheInvalidationInterceptor extends Interceptor {
  CacheInvalidationInterceptor(this._cacheManager);

  final NetworkCachingManager _cacheManager;

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final rawTags =
        response.requestOptions.extra[NetworkRequestExtras.invalidateCacheTags];
    if (rawTags is Iterable<String>) {
      await _cacheManager.invalidateTags(rawTags);
    }
    handler.next(response);
  }
}
