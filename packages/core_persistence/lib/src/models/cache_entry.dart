import 'package:equatable/equatable.dart';

/// Envelope stored inside `CachingManager` supporting optional TTL expiration.
class CacheEntry extends Equatable {
  const CacheEntry({
    required this.value,
    this.expiresAtEpochMillis,
  });

  /// Sentinel marker preventing collisions with user-supplied JSON maps
  /// that happen to contain a `"v"` key.
  static const String envelopeMarkerKey = '__core_cache_v1__';

  final String value;
  final int? expiresAtEpochMillis;

  bool isExpired(int nowEpochMillis) =>
      expiresAtEpochMillis != null && nowEpochMillis >= expiresAtEpochMillis!;

  Map<String, dynamic> toJson() => <String, dynamic>{
        envelopeMarkerKey: true,
        'v': value,
        if (expiresAtEpochMillis != null) 'exp': expiresAtEpochMillis,
      };

  static CacheEntry? tryFromJson(Map<String, dynamic> json) {
    if (json[envelopeMarkerKey] != true) return null;
    final rawValue = json['v'];
    if (rawValue is! String) return null;
    final rawExp = json['exp'];
    return CacheEntry(
      value: rawValue,
      expiresAtEpochMillis: rawExp is int ? rawExp : null,
    );
  }

  @override
  List<Object?> get props => [value, expiresAtEpochMillis];
}
