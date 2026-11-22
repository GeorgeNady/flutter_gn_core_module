import 'dart:async';

import 'package:core_persistence/core_persistence.dart';
import 'package:core_presentation/core_presentation.dart';
import 'package:core_screen_name_provider/core_screen_name_provider.dart';
import 'package:core_test_utilities/core_test_utilities.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart' show GetItHelper;

class _SampleUser {
  const _SampleUser(this.id, this.email);
  final int id;
  final String email;
}

class _FakePagingSource extends CorePagingSource<int, String> {
  @override
  Future<PagingLoadResult<int, String>> load(PagingLoadParams<int> params) async {
    final page = params.key ?? 1;
    if (page == 1) {
      return const PagingLoadPage<int, String>(
        data: ['a', 'b'],
        nextKey: 2,
      );
    }
    return const PagingLoadPage<int, String>(data: ['c']);
  }
}

void main() {
  test('FixtureFactory builds registered types and primitives', () {
    final factory = FixtureFactory(random: RandomData(seed: 42))
      ..register<_SampleUser>(
        (f) => _SampleUser(f.create<int>(), f.random.nextEmail()),
      );

    final users = factory.createList<_SampleUser>(count: 3);
    expect(users.length, 3);
    expect(users.first.email, endsWith('@example.test'));
  });

  test('TestStreamObserver records stream events and completion', () async {
    final controller = StreamController<int>();
    final observer = TestStreamObserver<int>(controller.stream);

    controller
      ..add(1)
      ..add(2);
    await controller.close();
    await Future<void>.delayed(Duration.zero);

    expect(observer.values, [1, 2]);
    expect(observer.isDone, isTrue);
    await observer.dispose();
  });

  test('collectPages drains multi-page CorePagingSource', () async {
    final items = await collectPages<int, String>(
      _FakePagingSource(),
      initialKey: 1,
    );
    expect(items, ['a', 'b', 'c']);
  });

  test('DI smoke test: core microPackages register cleanly together into GetIt',
      () async {
    final sl = GetIt.asNewInstance();
    final gh = GetItHelper(sl);

    await CoreUtilitiesPackageModule().init(gh);
    await CoreScreenNameProviderPackageModule().init(gh);
    await CorePersistencePackageModule().init(gh);
    await CorePresentationPackageModule().init(gh);

    expect(sl.isRegistered<TimeUtilsProvider>(), isTrue);
    expect(sl.isRegistered<ScreenNameProvider>(), isTrue);
    expect(
      sl.isRegistered<CachingManager>(instanceName: CachingQualifiers.inMemory),
      isTrue,
    );
    expect(sl.isRegistered<ActiveSessionManager>(), isTrue);
    expect(sl.isRegistered<DeepLinkManager>(), isTrue);

    await sl.reset();
  });
}
