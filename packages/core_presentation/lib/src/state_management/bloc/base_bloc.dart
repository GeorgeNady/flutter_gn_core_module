import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import 'base_event.dart';
import 'base_side_effect.dart';
import 'base_state.dart';

/// Base BLoC supporting both reactive [S] state and one-shot [SE] side effects.
abstract class BaseBloc<E extends BaseEvent, SE extends BaseSideEffect,
    S extends BaseState> extends Bloc<E, S> {
  BaseBloc(super.initialState);

  final StreamController<SE> _sideEffectController =
      StreamController<SE>.broadcast();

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
