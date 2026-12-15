part of 'ui_state.dart';

/// Loaded state carrying non-nullable [data].
final class UiSuccess<T> extends UiState<T> {
  const UiSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}
