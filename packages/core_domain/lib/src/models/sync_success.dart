part of 'sync_state.dart';

final class SyncSuccess<T> extends SyncState<T> {
  const SyncSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}
