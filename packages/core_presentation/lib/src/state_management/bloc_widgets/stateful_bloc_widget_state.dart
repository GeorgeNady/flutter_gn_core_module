import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/base_bloc.dart';
import '../bloc/base_event.dart';
import '../bloc/base_side_effect.dart';
import '../bloc/base_state.dart';
import 'stateful_bloc_widget.dart';

/// Base [State] for [StatefulBlocWidget] with automatic side-effect subscription.
abstract class StatefulBlocWidgetState<
    W extends StatefulBlocWidget<B>,
    B extends BaseBloc<BaseEvent, BaseSideEffect, BaseState>,
    SE extends BaseSideEffect> extends State<W> {
  late B bloc;
  StreamSubscription<BaseSideEffect>? _sideEffectSub;

  @override
  void initState() {
    super.initState();
    bloc = BlocProvider.of<B>(context, listen: false);
    _sideEffectSub = bloc.sideEffects.listen((effect) {
      if (mounted && effect is SE) {
        onSideEffect(context, effect);
      }
    });
  }

  void onSideEffect(BuildContext context, SE effect) {}

  @override
  void dispose() {
    unawaited(_sideEffectSub?.cancel());
    super.dispose();
  }
}
