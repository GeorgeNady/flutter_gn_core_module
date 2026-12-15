import 'package:dio/dio.dart';

/// Pluggable contract allowing consuming apps to attach custom headers per request.
abstract interface class HeadersProvider {
  Future<Map<String, String>> buildHeaders(RequestOptions options);
}
