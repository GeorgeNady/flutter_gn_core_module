import 'dart:async';

import 'package:core_presentation/core_presentation.dart';

/// Captures one-shot [BaseBloc.sideEffects] during BLoC tests.
class BlocSideEffectCollector<SE extends BaseSideEffect> {
  BlocSideEffectCollector(BaseBloc<BaseEvent, SE, BaseState> bloc) {
    _subscription = bloc.sideEffects.listen(_effects.add);
  }

  late final StreamSubscription<SE> _subscription;
  final List<SE> _effects = <SE>[];

  List<SE> get effects => List<SE>.unmodifiable(_effects);

  Future<void> dispose() => _subscription.cancel();
}
