import 'package:equatable/equatable.dart';

/// Base class for one-off BLoC side effects (navigation, snackbar, dialog, etc.).
abstract class BaseSideEffect extends Equatable {
  const BaseSideEffect();

  @override
  List<Object?> get props => [];
}
