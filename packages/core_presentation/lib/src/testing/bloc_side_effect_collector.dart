import 'dart:async';

import 'package:flutter_gn_mvi_bloc_widget/flutter_gn_mvi_bloc_widget.dart';

/// Test helper collecting emitted [BaseBloc.sideEffects] for easy assertions.
class BlocSideEffectCollector<SE extends BaseSideEffect> {
  BlocSideEffectCollector(BaseBloc<BaseEvent, SE, BaseState> bloc) {
    _subscription = bloc.sideEffects.listen(_effects.add);
  }

  final List<SE> _effects = <SE>[];
  late final StreamSubscription<SE> _subscription;

  List<SE> get effects => List<SE>.unmodifiable(_effects);

  Future<void> dispose() => _subscription.cancel();
}
