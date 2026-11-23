import 'package:dio/dio.dart';

import '../auth/token_provider.dart';
import '../enums/api_header_key.dart';
import '../enums/network_request_extras.dart';

/// Attaches `Authorization: Bearer <token>` unless `NetworkRequestExtras.skipAuth` is `true`.
class AuthorizationInterceptor extends Interceptor {
  AuthorizationInterceptor(
    this._tokenProvider, {
    this.scheme = 'Bearer',
  });

  final TokenProvider _tokenProvider;
  final String scheme;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra[NetworkRequestExtras.skipAuth] == true;
    if (!skipAuth) {
      final token = await _tokenProvider.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers[ApiHeaderKey.authorization] = '$scheme $token';
      }
    }
    handler.next(options);
  }
}
