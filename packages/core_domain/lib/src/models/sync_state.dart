import 'package:equatable/equatable.dart';

part 'sync_idle.dart';
part 'sync_loading.dart';
part 'sync_success.dart';
part 'sync_error.dart';

/// Represents asynchronous synchronization state for a domain resource [T].
sealed class SyncState<T> extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}
