import 'package:dio/dio.dart';

import '../config/ssl_configuration.dart';

/// Web no-op stub: TLS/certificate validation is managed by the browser.
void configureDioSsl(Dio dio, SslConfiguration ssl) {}
