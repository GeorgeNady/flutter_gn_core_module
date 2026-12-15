import 'package:core_domain/core_domain.dart';
import 'package:test/test.dart';

class _CustomDomainFailure extends CoreFailure {
  const _CustomDomainFailure({super.message, super.code});
}

class _DoubleUseCase implements CoreUseCase<int, int> {
  const _DoubleUseCase();

  @override
  Future<CoreResult<int>> call(int input) async =>
      input >= 0
          ? CoreSuccess<int>(input * 2)
          : const CoreError<int>(
              ValidationFailure(
                message: 'Must be non-negative',
                fieldErrors: {'input': 'negative'},
              ),
            );
}

class _PingUseCase implements CoreNoParamsUseCase<String> {
  const _PingUseCase();

  @override
  Future<CoreResult<String>> call() async => const CoreSuccess<String>('pong');
}

class _CounterStreamUseCase implements CoreStreamUseCase<int, int> {
  const _CounterStreamUseCase();

  @override
  Stream<CoreResult<int>> call(int input) async* {
    for (var i = 1; i <= input; i++) {
      yield CoreSuccess<int>(i);
    }
  }
}

void main() {
  group('CoreResult & CoreFailure', () {
    test('CoreSuccess preserves non-null data and transforms via map/flatMap', () {
      const result = CoreResult<int>.success(10);
      expect(result.isSuccess, isTrue);
      expect(result.isError, isFalse);
      expect(result.dataOrNull, 10);
      expect(result.dataOrThrow, 10);
      expect(result.map((v) => v * 3), const CoreSuccess<int>(30));
      expect(
        result.flatMap((v) => CoreSuccess<String>('val=$v')),
        const CoreSuccess<String>('val=10'),
      );
    });

    test('CoreError propagates non-generic extensible CoreFailure without cast', () {
      const failure = _CustomDomainFailure(code: 'E_CUSTOM', message: 'Boom');
      const result = CoreResult<int>.error(failure);

      expect(result.isError, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.failureOrNull, failure);
      expect(() => result.dataOrThrow, throwsA(failure));

      final mapped = result.map((v) => v.toString());
      expect(mapped, const CoreError<String>(failure));

      final folded = result.fold(
        onSuccess: (v) => 'ok:$v',
        onFailure: (f) => 'err:${f.code}',
      );
      expect(folded, 'err:E_CUSTOM');
    });
  });

  group('UseCase contracts', () {
    test('CoreUseCase returns CoreSuccess or CoreError', () async {
      const uc = _DoubleUseCase();
      expect(await uc(5), const CoreSuccess<int>(10));
      final err = await uc(-1);
      expect(err.failureOrNull, isA<ValidationFailure>());
    });

    test('CoreNoParamsUseCase executes without input', () async {
      const uc = _PingUseCase();
      expect(await uc(), const CoreSuccess<String>('pong'));
    });

    test('CoreStreamUseCase emits CoreResult stream', () async {
      const uc = _CounterStreamUseCase();
      await expectLater(
        uc(2),
        emitsInOrder([
          const CoreSuccess<int>(1),
          const CoreSuccess<int>(2),
          emitsDone,
        ]),
      );
    });
  });
}
