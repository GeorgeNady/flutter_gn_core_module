part of 'ui_state.dart';

/// Error state carrying a domain [CoreFailure] and optional [previousData].
final class UiFailure<T> extends UiState<T> {
  const UiFailure(this.failure, {this.previousData});

  final CoreFailure failure;
  final T? previousData;

  @override
  List<Object?> get props => [failure, previousData];
}
