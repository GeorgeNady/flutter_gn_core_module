import 'package:equatable/equatable.dart';

/// Configuration for paginated data loading.
class PagingConfig extends Equatable {
  const PagingConfig({
    this.pageSize = 20,
    this.initialPage = 1,
    this.prefetchDistance = 5,
  }) : assert(pageSize > 0, 'pageSize must be positive');

  final int pageSize;
  final int initialPage;
  final int prefetchDistance;

  @override
  List<Object?> get props => [pageSize, initialPage, prefetchDistance];
}

/// Parameters passed to [CorePagingSource.load].
class PagingLoadParams<Key> extends Equatable {
  const PagingLoadParams({
    required this.key,
    required this.loadSize,
  });

  final Key? key;
  final int loadSize;

  @override
  List<Object?> get props => [key, loadSize];
}

/// Result of a single page load operation.
sealed class PagingLoadResult<Key, Value> extends Equatable {
  const PagingLoadResult();
}

final class PagingLoadPage<Key, Value> extends PagingLoadResult<Key, Value> {
  const PagingLoadPage({
    required this.data,
    this.prevKey,
    this.nextKey,
  });

  final List<Value> data;
  final Key? prevKey;
  final Key? nextKey;

  bool get hasMore => nextKey != null;

  @override
  List<Object?> get props => [data, prevKey, nextKey];
}

final class PagingLoadError<Key, Value> extends PagingLoadResult<Key, Value> {
  const PagingLoadError(this.error, {this.stackTrace});

  final Object error;
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => [error, stackTrace];
}

/// Abstract data source for key-based pagination (page numbers, cursors, offsets).
abstract class CorePagingSource<Key, Value> {
  Future<PagingLoadResult<Key, Value>> load(PagingLoadParams<Key> params);
}

/// Immutable UI-friendly snapshot of paginated state.
class PagingState<Key, Value> extends Equatable {
  const PagingState({
    this.items = const [],
    this.nextKey,
    this.isLoading = false,
    this.hasReachedEnd = false,
    this.error,
  });

  final List<Value> items;
  final Key? nextKey;
  final bool isLoading;
  final bool hasReachedEnd;
  final Object? error;

  PagingState<Key, Value> copyWith({
    List<Value>? items,
    Key? nextKey,
    bool clearNextKey = false,
    bool? isLoading,
    bool? hasReachedEnd,
    Object? error,
    bool clearError = false,
  }) =>
      PagingState<Key, Value>(
        items: items ?? this.items,
        nextKey: clearNextKey ? null : (nextKey ?? this.nextKey),
        isLoading: isLoading ?? this.isLoading,
        hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
        error: clearError ? null : (error ?? this.error),
      );

  @override
  List<Object?> get props => [items, nextKey, isLoading, hasReachedEnd, error];
}
