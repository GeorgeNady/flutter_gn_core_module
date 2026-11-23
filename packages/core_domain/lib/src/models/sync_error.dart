part of 'sync_state.dart';

final class SyncError<T> extends SyncState<T> {
  const SyncError(this.error, {this.previousData});

  final Object error;
  final T? previousData;

  @override
  List<Object?> get props => [error, previousData];
}
