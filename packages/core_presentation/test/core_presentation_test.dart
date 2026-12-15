import 'package:core_domain/core_domain.dart';
import 'package:core_presentation/core_presentation.dart';
import 'package:core_presentation/testing.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

final class _TriggerEvent extends BaseEvent {
  const _TriggerEvent();
}

final class _ToastEffect extends BaseSideEffect with Equatable {
  const _ToastEffect(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

final class _CounterState extends BaseState {
  const _CounterState(this.count);
  final int count;

  @override
  List<Object?> get props => [count];
}

class _CounterBloc extends BaseBloc<_TriggerEvent, _ToastEffect, _CounterState> {
  _CounterBloc() : super(const _CounterState(0)) {
    on<_TriggerEvent>((event, emit) {
      emit(_CounterState(state.count + 1));
      emitSideEffect(_ToastEffect('count=${state.count}'));
    });
  }
}

void main() {
  group('UiState', () {
    test('converts CoreResult and preserves previousData', () {
      const initial = UiInitial<String>();
      expect(initial.isInitial, isTrue);
      expect(initial.dataOrNull, isNull);

      const loading = UiLoading<String>(previousData: 'old');
      expect(loading.isLoading, isTrue);
      expect(loading.dataOrNull, 'old');

      final success = UiState.fromResult(const CoreSuccess<String>('new'));
      expect(success, const UiSuccess<String>('new'));
      expect(success.dataOrNull, 'new');

      final failure = UiState.fromResult<String>(
        const CoreError<String>(NoInternetFailure()),
        previousData: 'new',
      );
      expect(failure.isFailure, isTrue);
      expect(failure.failureOrNull, isA<NoInternetFailure>());
      expect(failure.dataOrNull, 'new');
    });
  });

  group('BlocSideEffectListener & BlocSideEffectCollector', () {
    test('collector records emitted side effects', () async {
      final bloc = _CounterBloc();
      final collector = BlocSideEffectCollector<_ToastEffect>(bloc);

      bloc.add(const _TriggerEvent());
      await Future<void>.delayed(Duration.zero);

      expect(collector.effects, [const _ToastEffect('count=1')]);
      await collector.dispose();
      await bloc.close();
    });

    testWidgets('listener re-subscribes when explicit bloc instance changes',
        (tester) async {
      final blocA = _CounterBloc();
      final blocB = _CounterBloc();
      addTearDown(blocA.close);
      addTearDown(blocB.close);
      final received = <String>[];

      Widget buildApp(_CounterBloc activeBloc) => Directionality(
            textDirection: TextDirection.ltr,
            child: BlocProvider<_CounterBloc>.value(
              value: activeBloc,
              child: BlocSideEffectListener<_CounterBloc, _ToastEffect>(
                bloc: activeBloc,
                onSideEffect: (_, effect) => received.add(effect.message),
                child: const SizedBox.shrink(),
              ),
            ),
          );

      await tester.pumpWidget(buildApp(blocA));
      blocA.add(const _TriggerEvent());
      await tester.pump();
      expect(received, ['count=1']);

      await tester.pumpWidget(buildApp(blocB));
      blocA.add(const _TriggerEvent());
      blocB.add(const _TriggerEvent());
      await tester.pump();
      expect(received, ['count=1', 'count=1']);
    });
  });
}
