import 'dart:convert';

import 'cache_entry.dart';

/// Encodes and decodes [CacheEntry] envelopes with collision-safe markers.
abstract final class CacheEntryCodec {
  static String encode(String value, {int? expiresAtEpochMillis}) =>
      jsonEncode(
        CacheEntry(
          value: value,
          expiresAtEpochMillis: expiresAtEpochMillis,
        ).toJson(),
      );

  /// Decodes a stored payload.
  ///
  /// If [raw] is a valid [CacheEntry] envelope, returns that entry.
  /// Otherwise treats [raw] as a legacy/plain non-expiring string value.
  static CacheEntry decode(String raw) {
    if (raw.startsWith('{')) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final entry = CacheEntry.tryFromJson(decoded);
          if (entry != null) return entry;
        }
      } on Object {
        // Fall through and treat as plain value.
      }
    }
    return CacheEntry(value: raw);
  }
}
