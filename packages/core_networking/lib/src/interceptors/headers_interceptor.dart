import 'package:core_utilities/core_utilities.dart';
import 'package:dio/dio.dart';

import '../auth/headers_provider.dart';
import '../enums/api_header_key.dart';

/// Injects standard headers (`Accept-Language`) plus any app-specific headers via [HeadersProvider].
class HeadersInterceptor extends Interceptor {
  HeadersInterceptor({
    LocaleManager? localeManager,
    HeadersProvider? headersProvider,
  })  : _localeManager = localeManager,
        _headersProvider = headersProvider;

  final LocaleManager? _localeManager;
  final HeadersProvider? _headersProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_localeManager != null) {
      options.headers.putIfAbsent(
        ApiHeaderKey.acceptLanguage,
        () => _localeManager.languageCode,
      );
    }

    if (_headersProvider != null) {
      final customHeaders = await _headersProvider.buildHeaders(options);
      options.headers.addAll(customHeaders);
    }

    handler.next(options);
  }
}
