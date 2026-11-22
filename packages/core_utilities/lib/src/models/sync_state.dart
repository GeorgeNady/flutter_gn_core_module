import 'package:equatable/equatable.dart';

/// Represents asynchronous synchronization state for a resource of type [T].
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
