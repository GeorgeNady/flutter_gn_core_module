part of 'ui_state.dart';

/// Loading state optionally preserving [previousData] for smooth refresh UIs.
final class UiLoading<T> extends UiState<T> {
  const UiLoading({this.previousData});

  final T? previousData;

  @override
  List<Object?> get props => [previousData];
}
