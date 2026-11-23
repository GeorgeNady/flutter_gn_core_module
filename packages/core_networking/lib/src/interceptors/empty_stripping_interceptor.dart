import 'package:dio/dio.dart';

import '../enums/network_request_extras.dart';
import '../models/empty_json_value_stripper.dart';

/// Strips empty string values from outgoing JSON payloads when enabled.
class EmptyStrippingInterceptor extends Interceptor {
  EmptyStrippingInterceptor({
    EmptyJsonValueStripper? stripper,
    this.stripByDefault = false,
  }) : _stripper = stripper ?? const EmptyJsonValueStripper();

  final EmptyJsonValueStripper _stripper;
  final bool stripByDefault;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final shouldStrip =
        options.extra[NetworkRequestExtras.stripEmptyJson] as bool? ??
            stripByDefault;
    if (shouldStrip && (options.data is Map || options.data is List)) {
      options.data = _stripper.strip(options.data);
    }
    handler.next(options);
  }
}
