part of 'ui_state.dart';

/// Idle state before any data load has been triggered.
final class UiInitial<T> extends UiState<T> {
  const UiInitial();

  @override
  List<Object?> get props => const <Object?>[];
}
