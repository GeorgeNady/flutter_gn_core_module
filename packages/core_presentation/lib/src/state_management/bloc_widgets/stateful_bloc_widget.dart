import 'package:flutter/widgets.dart';

import '../bloc/base_bloc.dart';
import '../bloc/base_event.dart';
import '../bloc/base_side_effect.dart';
import '../bloc/base_state.dart';

/// Stateful widget wired to an ancestor [BaseBloc].
abstract class StatefulBlocWidget<
    B extends BaseBloc<BaseEvent, BaseSideEffect, BaseState>>
    extends StatefulWidget {
  const StatefulBlocWidget({super.key});
}
