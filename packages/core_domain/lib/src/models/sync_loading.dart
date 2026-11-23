part of 'sync_state.dart';

final class SyncLoading<T> extends SyncState<T> {
  const SyncLoading({this.previousData});

  final T? previousData;

  @override
  List<Object?> get props => [previousData];
}
