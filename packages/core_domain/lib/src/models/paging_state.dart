import 'package:equatable/equatable.dart';

import 'paginated_result.dart';

/// Immutable pagination state designed for direct use inside `BaseBloc` states.
class PagingState<Key, T> extends Equatable {
  const PagingState({
    this.items = const [],
    this.nextKey,
    this.isLoading = false,
    this.hasReachedEnd = false,
    this.error,
  });

  final List<T> items;
  final Key? nextKey;
  final bool isLoading;
  final bool hasReachedEnd;
  final Object? error;

  PagingState<Key, T> appendPage(PaginatedResult<Key, T> page) =>
      PagingState<Key, T>(
        items: List<T>.unmodifiable(<T>[...items, ...page.items]),
        nextKey: page.nextKey,
        isLoading: false,
        hasReachedEnd: !page.hasMore,
      );

  PagingState<Key, T> copyWith({
    List<T>? items,
    Key? nextKey,
    bool clearNextKey = false,
    bool? isLoading,
    bool? hasReachedEnd,
    Object? error,
    bool clearError = false,
  }) =>
      PagingState<Key, T>(
        items: items ?? this.items,
        nextKey: clearNextKey ? null : (nextKey ?? this.nextKey),
        isLoading: isLoading ?? this.isLoading,
        hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [items, nextKey, isLoading, hasReachedEnd, error];
}
