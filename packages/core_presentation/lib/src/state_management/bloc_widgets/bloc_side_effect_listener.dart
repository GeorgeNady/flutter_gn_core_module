import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../mvi/bloc/base_bloc.dart';
import '../mvi/widgets/stateful_bloc_widget.dart';
import '../mvi/widgets/stateless_bloc_widget.dart';

/// Standalone listener widget for reacting to [BaseBloc.sideEffects] without
/// subclassing [StatefulBlocWidget] or [StatelessBlocWidget].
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
  B? _bloc;
  StreamSubscription<SE>? _subscription;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSubscription();
  }

  @override
  void didUpdateWidget(covariant BlocSideEffectListener<B, SE> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bloc != widget.bloc) {
      _syncSubscription();
    }
  }

  void _syncSubscription() {
    final targetBloc = widget.bloc ?? context.read<B>();
    if (identical(targetBloc, _bloc)) return;

    unawaited(_subscription?.cancel());
    _bloc = targetBloc;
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
