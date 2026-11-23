import 'dart:async';

import 'package:core_biometric/core_biometric.dart';
import 'package:core_crypto/core_crypto.dart';
import 'package:core_device/core_device.dart';
import 'package:core_networking/core_networking.dart';
import 'package:core_persistence/core_persistence.dart';
import 'package:core_presentation/core_presentation.dart';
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

  test('Full DI smoke test: all 7 microPackages compose cleanly into one GetIt',
      () async {
    final sl = GetIt.asNewInstance();
    final gh = GetItHelper(sl);

    await CoreUtilitiesPackageModule().init(gh);
    await CoreCryptoPackageModule().init(gh);
    await CoreNetworkingPackageModule().init(gh);
    await CorePersistencePackageModule().init(gh);
    await CoreBiometricPackageModule().init(gh);
    await CoreDevicePackageModule().init(gh);
    await CorePresentationPackageModule().init(gh);

    expect(sl.isRegistered<TimeUtilsProvider>(), isTrue);
    expect(sl.isRegistered<ConfigurationManager>(), isTrue);
    expect(sl.isRegistered<CryptoManager>(), isTrue);
    expect(sl.isRegistered<SignatureProvider>(), isTrue);
    expect(sl.isRegistered<DioFactory>(), isTrue);
    expect(sl.isRegistered<SafeApiCaller>(), isTrue);
    expect(sl.isRegistered<ApiRateLimiter>(), isTrue);
    expect(sl.isRegistered<NetworkCachingManager>(), isTrue);
    expect(sl.isRegistered<ConnectivityMonitor>(), isTrue);
    expect(sl.isRegistered<DeviceInfoProvider>(), isTrue);
    expect(sl.isRegistered<BiometricProvider>(), isTrue);
    expect(sl.isRegistered<BiometricSessionHolder>(), isTrue);
    expect(
      sl.isRegistered<CachingManager>(instanceName: CachingQualifiers.secure),
      isTrue,
    );
    expect(sl.isRegistered<ScreenNameProvider>(), isTrue);
    expect(sl.isRegistered<ActiveSessionManager>(), isTrue);
    expect(sl.isRegistered<DeepLinkManager>(), isTrue);

    await sl.reset();
  });
}
