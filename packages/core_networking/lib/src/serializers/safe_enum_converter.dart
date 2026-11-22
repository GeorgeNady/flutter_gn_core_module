import 'package:json_annotation/json_annotation.dart';

/// Fault-tolerant [JsonConverter] for enums that falls back to [unknownValue]
/// when the backend introduces a new enum constant.
class SafeEnumConverter<T extends Enum> implements JsonConverter<T, String?> {
  const SafeEnumConverter({
    required this.values,
    required this.unknownValue,
    this.caseInsensitive = true,
  });

  final List<T> values;
  final T unknownValue;
  final bool caseInsensitive;

  @override
  T fromJson(String? json) {
    if (json == null || json.isEmpty) return unknownValue;
    final target = caseInsensitive ? json.toLowerCase() : json;
    for (final value in values) {
      final candidate = caseInsensitive ? value.name.toLowerCase() : value.name;
      if (candidate == target) return value;
    }
    return unknownValue;
  }

  @override
  String toJson(T object) => object.name;
}
