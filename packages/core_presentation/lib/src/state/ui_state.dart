import 'package:core_domain/core_domain.dart';
import 'package:equatable/equatable.dart';

part 'ui_failure.dart';
part 'ui_initial.dart';
part 'ui_loading.dart';
part 'ui_success.dart';

/// Composable presentation-layer async state for screens and widgets.
sealed class UiState<T> extends Equatable {
  const UiState();

  /// Converts a domain [CoreResult] directly into a [UiSuccess] or [UiFailure].
  static UiState<T> fromResult<T>(
    CoreResult<T> result, {
    T? previousData,
  }) =>
      switch (result) {
        CoreSuccess<T>(:final data) => UiSuccess<T>(data),
        CoreError<T>(:final failure) =>
          UiFailure<T>(failure, previousData: previousData),
      };

  bool get isInitial => this is UiInitial<T>;
  bool get isLoading => this is UiLoading<T>;
  bool get isSuccess => this is UiSuccess<T>;
  bool get isFailure => this is UiFailure<T>;

  T? get dataOrNull => switch (this) {
        UiInitial<T>() => null,
        UiLoading<T>(:final previousData) => previousData,
        UiSuccess<T>(:final data) => data,
        UiFailure<T>(:final previousData) => previousData,
      };

  CoreFailure? get failureOrNull => switch (this) {
        UiFailure<T>(:final failure) => failure,
        _ => null,
      };
}
