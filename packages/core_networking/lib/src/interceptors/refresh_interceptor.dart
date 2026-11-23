import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';

import '../auth/token_refresher.dart';
import '../enums/api_header_key.dart';
import '../enums/http_error_code.dart';
import '../enums/network_global_error_codes.dart';
import '../enums/network_request_extras.dart';

/// Queued 401 token refresh interceptor. Optionally broadcasts a global
/// `NETWORK_SESSION_EXPIRED` event via [GlobalErrorSender] if refresh fails.
class RefreshInterceptor extends QueuedInterceptor {
  RefreshInterceptor({
    required Dio dio,
    required TokenRefresher tokenRefresher,
    this.scheme = 'Bearer',
    this.onRefreshFailed,
    this.globalErrorSender,
  })  : _dio = dio,
        _tokenRefresher = tokenRefresher;

  final Dio _dio;
  final TokenRefresher _tokenRefresher;
  final String scheme;
  final Future<void> Function()? onRefreshFailed;
  final GlobalErrorSender? globalErrorSender;

  static const _retriedKey = '_core_refresh_retried';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra[_retriedKey] == true;
    final skipAuth =
        err.requestOptions.extra[NetworkRequestExtras.skipAuth] == true;

    if (statusCode != HttpErrorCode.unauthorized || alreadyRetried || skipAuth) {
      handler.next(err);
      return;
    }

    try {
      final newToken = await _tokenRefresher.refreshToken();
      if (newToken == null || newToken.isEmpty) {
        await _notifyRefreshFailure();
        handler.next(err);
        return;
      }

      final requestOptions = err.requestOptions;
      requestOptions.headers[ApiHeaderKey.authorization] = '$scheme $newToken';
      requestOptions.extra[_retriedKey] = true;

      final response = await _dio.fetch<dynamic>(requestOptions);
      handler.resolve(response);
    } catch (_) {
      await _notifyRefreshFailure();
      handler.next(err);
    }
  }

  Future<void> _notifyRefreshFailure() async {
    await onRefreshFailed?.call();
    globalErrorSender?.emitError(
      const GlobalErrorEvent(
        code: NetworkGlobalErrorCodes.sessionExpired,
        message: 'Session expired and token refresh failed.',
      ),
    );
  }
}
