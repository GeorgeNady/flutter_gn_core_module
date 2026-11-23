import 'package:equatable/equatable.dart';

/// Immutable page payload returned by paginated repositories and use cases.
class PaginatedResult<Key, T> extends Equatable {
  const PaginatedResult({
    required this.items,
    this.nextKey,
    this.totalCount,
  });

  final List<T> items;
  final Key? nextKey;
  final int? totalCount;

  bool get hasMore => nextKey != null;

  @override
  List<Object?> get props => [items, nextKey, totalCount];
}
