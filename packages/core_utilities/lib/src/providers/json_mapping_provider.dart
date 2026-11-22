import 'dart:convert';

import 'package:injectable/injectable.dart';

/// Safe JSON serialization/deserialization provider.
abstract interface class JsonMappingProvider {
  String encode(Object? value);

  Map<String, dynamic>? decodeMap(String source);

  List<dynamic>? decodeList(String source);

  T? decodeObject<T>(
    String source,
    T Function(Map<String, dynamic> json) fromJson,
  );
}

@LazySingleton(as: JsonMappingProvider)
class JsonMappingProviderImpl implements JsonMappingProvider {
  const JsonMappingProviderImpl();

  @override
  String encode(Object? value) => jsonEncode(value);

  @override
  Map<String, dynamic>? decodeMap(String source) {
    try {
      final decoded = jsonDecode(source);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  List<dynamic>? decodeList(String source) {
    try {
      final decoded = jsonDecode(source);
      return decoded is List<dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  @override
  T? decodeObject<T>(
    String source,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final map = decodeMap(source);
    if (map == null) return null;
    return fromJson(map);
  }
}
