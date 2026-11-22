import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/base_bloc.dart';

/// Stateless widget wired to an ancestor [BaseBloc] provided via [BlocProvider].
abstract class StatelessBlocWidget<
    B extends BaseBloc<BaseEvent, BaseSideEffect, BaseState>>
    extends StatelessWidget {
  const StatelessBlocWidget({super.key});

  Widget buildWithBloc(BuildContext context, B bloc);

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<B>(context);
    return buildWithBloc(context, bloc);
  }
}

/// Stateful widget wired to an ancestor [BaseBloc], with built-in side-effect subscription.
abstract class StatefulBlocWidget<
    B extends BaseBloc<BaseEvent, BaseSideEffect, BaseState>>
    extends StatefulWidget {
  const StatefulBlocWidget({super.key});
}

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

  /// Override to react to one-shot side effects (navigation, dialogs, snackbars).
  void onSideEffect(BuildContext context, SE effect) {}

  @override
  void dispose() {
    unawaited(_sideEffectSub?.cancel());
    super.dispose();
  }
}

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
    final targetBloc = widget.bloc ?? BlocProvider.of<B>(context, listen: false);
    _subscription = targetBloc.sideEffects.listen((effect) {
      if (mounted) {
        widget.onSideEffect(context, effect);
      }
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
