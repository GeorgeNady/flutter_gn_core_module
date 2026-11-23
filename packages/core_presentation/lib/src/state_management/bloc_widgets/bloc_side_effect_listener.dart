import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/base_bloc.dart';
import '../bloc/base_event.dart';
import '../bloc/base_side_effect.dart';
import '../bloc/base_state.dart';

/// Standalone listener widget for reacting to [BaseBloc.sideEffects] without subclassing.
class BlocSideEffectListener<
    B extends BaseBloc<BaseEvent, SE, BaseState>,
    SE extends BaseSideEffect> extends StatefulWidget {
  const BlocSideEffectListener({
    super.key,
    required this.onSideEffect,
    required this.child,
    this.bloc,
  });

  final B? bloc;
  final void Function(BuildContext context, SE effect) onSideEffect;
  final Widget child;

  @override
  State<BlocSideEffectListener<B, SE>> createState() =>
      _BlocSideEffectListenerState<B, SE>();
}

class _BlocSideEffectListenerState<
    B extends BaseBloc<BaseEvent, SE, BaseState>,
    SE extends BaseSideEffect> extends State<BlocSideEffectListener<B, SE>> {
  StreamSubscription<SE>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(covariant BlocSideEffectListener<B, SE> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bloc != widget.bloc) {
      unawaited(_subscription?.cancel());
      _subscribe();
    }
  }

  void _subscribe() {
    final targetBloc =
        widget.bloc ?? BlocProvider.of<B>(context, listen: false);
    _subscription = targetBloc.sideEffects.listen((effect) {
      if (mounted) widget.onSideEffect(context, effect);
    });
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
