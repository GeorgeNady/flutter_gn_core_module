import 'package:equatable/equatable.dart';

/// Per-request caching configuration attached via `RequestOptions.extra[NetworkRequestExtras.cachePolicy]`.
class NetworkCachePolicy extends Equatable {
  const NetworkCachePolicy({
    required this.ttl,
    this.tags = const <String>[],
    this.forceRefresh = false,
  });

  final Duration ttl;
  final List<String> tags;
  final bool forceRefresh;

  @override
  List<Object?> get props => [ttl, tags, forceRefresh];
}
