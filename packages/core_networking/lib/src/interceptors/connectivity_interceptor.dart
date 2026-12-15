import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';

import '../models/network_exception.dart';

/// Short-circuits requests immediately when the device has no connectivity.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor(this._connectivityMonitor);

  final ConnectivityMonitor _connectivityMonitor;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!await _connectivityMonitor.isConnected) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const NetworkException(
            'No internet connection',
            statusCode: 0,
          ),
          message: 'No internet connection',
        ),
      );
      return;
    }
    handler.next(options);
  }
}
