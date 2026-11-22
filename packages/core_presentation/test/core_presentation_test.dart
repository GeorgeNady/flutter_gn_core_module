import 'package:core_presentation/core_presentation.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_test/flutter_test.dart';

final class _CounterIncrement extends BaseEvent {
  const _CounterIncrement();
}

final class _CounterMilestone extends BaseSideEffect {
  const _CounterMilestone(this.value);
  final int value;

  @override
  List<Object?> get props => [value];
}

final class _CounterState extends BaseState {
  const _CounterState(this.count);
  final int count;

  @override
  List<Object?> get props => [count];
}

class _CounterBloc
    extends BaseBloc<_CounterIncrement, _CounterMilestone, _CounterState> {
  _CounterBloc() : super(const _CounterState(0)) {
    on<_CounterIncrement>((event, emit) {
      final next = state.count + 1;
      emit(_CounterState(next));
      if (next == 2) {
        emitSideEffect(_CounterMilestone(next));
      }
    });
  }
}

class _SampleUseCase extends CoreResultUseCase<NoParams, String> {
  _SampleUseCase(this.result);
  final RestResult<String> result;

  @override
  Future<CoreResult<String>> execute(NoParams input) async => switch (result) {
        final RestResultSuccess<String> s => handleSuccess(s),
        final RestResultFailure<String> f => handleFailure(f),
      };
}

class _SimpleMatcher implements DeepLinkMatcher {
  @override
  DeepLinkRoute? match(Uri uri) {
    if (uri.path == '/items') {
      return DeepLinkRoute(
        path: '/items',
        queryParameters: uri.queryParameters,
      );
    }
    return null;
  }
}

void main() {
  group('BaseBloc', () {
    test('emits states and one-shot side effects', () async {
      final bloc = _CounterBloc();
      final effects = <_CounterMilestone>[];
      final sub = bloc.sideEffects.listen(effects.add);

      bloc
        ..add(const _CounterIncrement())
        ..add(const _CounterIncrement());

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.count, 2);
      expect(effects, [const _CounterMilestone(2)]);

      await sub.cancel();
      await bloc.close();
    });
  });

  group('CoreResultUseCase', () {
    test('maps RestResultSuccess to CoreSuccess and RestResultFailure to CoreFailure',
        () async {
      final okUseCase = _SampleUseCase(
        const RestResultSuccess<String>(code: 200, value: 'data'),
      );
      expect(
        await okUseCase(const NoParams()),
        const CoreSuccess<String>(code: 200, data: 'data'),
      );

      final unauthUseCase = _SampleUseCase(
        RestResultFailure<String>(
          errorType: const NetworkConnectionError(
            NetworkConnectionErrorType.unauthorized,
          ),
          errorReason: 'Unauthorized',
          exception: Exception('401'),
        ),
      );
      expect(
        await unauthUseCase(const NoParams()),
        isA<CoreUnauthorizedFailure<String>>(),
      );
    });
  });

  group('DeepLinkManagerImpl', () {
    test('resolves registered matchers and buffers pending routes', () {
      final manager = DeepLinkManagerImpl()..registerMatcher(_SimpleMatcher());
      final route = manager.resolve(Uri.parse('https://app.test/items?id=7'));

      expect(
        route,
        const DeepLinkRoute(
          path: '/items',
          queryParameters: <String, String>{'id': '7'},
        ),
      );

      manager.storePendingLink(route!);
      expect(manager.consumePendingLink(), route);
      expect(manager.consumePendingLink(), isNull);
    });
  });
}
