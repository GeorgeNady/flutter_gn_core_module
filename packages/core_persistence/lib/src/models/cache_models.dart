import 'package:equatable/equatable.dart';

/// Extensible, domain-agnostic cache key.
///
/// Consuming apps declare keys as `const CacheKey('user_profile')` or
/// `const CacheKey('auth_token', encrypted: true)` without modifying core.
class CacheKey extends Equatable {
  const CacheKey(
    this.name, {
    this.encrypted = false,
  });

  final String name;
  final bool encrypted;

  @override
  List<Object?> get props => [name, encrypted];
}

/// Envelope stored inside [CachingManager] supporting optional TTL expiration.
class CacheEntry extends Equatable {
  const CacheEntry({
    required this.value,
    this.expiresAtEpochMillis,
  });

  final String value;
  final int? expiresAtEpochMillis;

  bool isExpired(int nowEpochMillis) =>
      expiresAtEpochMillis != null && nowEpochMillis >= expiresAtEpochMillis!;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'v': value,
        if (expiresAtEpochMillis != null) 'exp': expiresAtEpochMillis,
      };

  factory CacheEntry.fromJson(Map<String, dynamic> json) => CacheEntry(
        value: json['v']?.toString() ?? '',
        expiresAtEpochMillis: json['exp'] is int ? json['exp'] as int : null,
      );

  @override
  List<Object?> get props => [value, expiresAtEpochMillis];
}
