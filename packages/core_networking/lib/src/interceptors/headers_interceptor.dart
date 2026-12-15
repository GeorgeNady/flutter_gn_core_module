import 'package:dio/dio.dart';

import '../enums/api_header_key.dart';
import 'headers_provider.dart';

/// Injects standard headers (`Accept-Language` via [languageCodeProvider])
/// plus any app-specific headers via [HeadersProvider].
class HeadersInterceptor extends Interceptor {
  HeadersInterceptor({
    String? Function()? languageCodeProvider,
    HeadersProvider? headersProvider,
  })  : _languageCodeProvider = languageCodeProvider,
        _headersProvider = headersProvider;

  final String? Function()? _languageCodeProvider;
  final HeadersProvider? _headersProvider;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final languageCode = _languageCodeProvider?.call();
    if (languageCode != null && languageCode.isNotEmpty) {
      options.headers.putIfAbsent(
        ApiHeaderKey.acceptLanguage,
        () => languageCode,
      );
    }

    if (_headersProvider != null) {
      final customHeaders = await _headersProvider.buildHeaders(options);
      options.headers.addAll(customHeaders);
    }

    handler.next(options);
  }
}
