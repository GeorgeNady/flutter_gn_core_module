import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Base class for all BLoC input events.
abstract class BaseEvent extends Equatable {
  const BaseEvent();

  @override
  List<Object?> get props => [];
}

/// Base class for one-off BLoC side effects (navigation, snackbar, dialog, etc.).
abstract class BaseSideEffect extends Equatable {
  const BaseSideEffect();

  @override
  List<Object?> get props => [];
}

/// Base class for all immutable BLoC UI states.
abstract class BaseState extends Equatable {
  const BaseState();

  @override
  List<Object?> get props => [];
}

/// Revamped base BLoC supporting both reactive [S] state and one-shot [SE] side effects.
abstract class BaseBloc<E extends BaseEvent, SE extends BaseSideEffect,
    S extends BaseState> extends Bloc<E, S> {
  BaseBloc(super.initialState);

  final StreamController<SE> _sideEffectController =
      StreamController<SE>.broadcast();

  /// Stream of one-off side effects consumed by UI widgets.
  Stream<SE> get sideEffects => _sideEffectController.stream;

  @protected
  void emitSideEffect(SE effect) {
    if (!_sideEffectController.isClosed) {
      _sideEffectController.add(effect);
    }
  }

  @override
  Future<void> close() async {
    await _sideEffectController.close();
    await super.close();
  }
}
