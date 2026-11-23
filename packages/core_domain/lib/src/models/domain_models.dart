import 'package:equatable/equatable.dart';

/// Flutter/BLoC-friendly pagination request (supports page-number or cursor APIs).
class PageRequest<Key> extends Equatable {
  const PageRequest({
    this.key,
    this.pageSize = 20,
  }) : assert(pageSize > 0, 'pageSize must be positive');

  final Key? key;
  final int pageSize;

  @override
  List<Object?> get props => [key, pageSize];
}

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

/// Represents asynchronous synchronization state for a domain resource [T].
sealed class SyncState<T> extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

final class SyncIdle<T> extends SyncState<T> {
  const SyncIdle();
}

final class SyncLoading<T> extends SyncState<T> {
  const SyncLoading({this.previousData});

  final T? previousData;

  @override
  List<Object?> get props => [previousData];
}

final class SyncSuccess<T> extends SyncState<T> {
  const SyncSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

final class SyncError<T> extends SyncState<T> {
  const SyncError(this.error, {this.previousData});

  final Object error;
  final T? previousData;

  @override
  List<Object?> get props => [error, previousData];
}
