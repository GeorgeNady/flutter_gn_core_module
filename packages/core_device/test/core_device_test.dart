import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core_device/core_device.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:mocktail/mocktail.dart';

class _MockConnectivity extends Mock implements Connectivity {}

class _MockInternetConnection extends Mock implements InternetConnection {}

void main() {
  group('ConnectivityMonitorImpl', () {
    late _MockConnectivity connectivity;
    late _MockInternetConnection internetConnection;
    late ConnectivityMonitorImpl monitor;

    setUp(() {
      connectivity = _MockConnectivity();
      internetConnection = _MockInternetConnection();
      monitor = ConnectivityMonitorImpl(connectivity, internetConnection);
    });

    test('maps wifi and none connectivity results', () async {
      when(() => connectivity.checkConnectivity()).thenAnswer(
        (_) async => <ConnectivityResult>[ConnectivityResult.wifi],
      );
      expect(await monitor.getCurrentStatus(), ConnectionStatus.wifi);
      expect(await monitor.isConnected, isTrue);

      when(() => connectivity.checkConnectivity()).thenAnswer(
        (_) async => <ConnectivityResult>[ConnectivityResult.none],
      );
      expect(await monitor.getCurrentStatus(), ConnectionStatus.none);
      expect(await monitor.isConnected, isFalse);
    });

    test('hasInternetAccess short-circuits when offline and probes when online',
        () async {
      when(() => connectivity.checkConnectivity()).thenAnswer(
        (_) async => <ConnectivityResult>[ConnectivityResult.none],
      );
      expect(await monitor.hasInternetAccess, isFalse);
      verifyNever(() => internetConnection.hasInternetAccess);

      when(() => connectivity.checkConnectivity()).thenAnswer(
        (_) async => <ConnectivityResult>[ConnectivityResult.wifi],
      );
      when(() => internetConnection.hasInternetAccess)
          .thenAnswer((_) async => true);
      expect(await monitor.hasInternetAccess, isTrue);
      verify(() => internetConnection.hasInternetAccess).called(1);
    });
  });

  group('DeviceInfo', () {
    test('supports typed DevicePlatform and value equality', () {
      const a = DeviceInfo(
        platform: DevicePlatform.ios,
        model: 'iPhone16,1',
        osVersion: '18.0',
        appName: 'Demo',
        appVersion: '1.0.0',
        buildNumber: '1',
        packageName: 'com.example.demo',
      );
      const b = DeviceInfo(
        platform: DevicePlatform.ios,
        model: 'iPhone16,1',
        osVersion: '18.0',
        appName: 'Demo',
        appVersion: '1.0.0',
        buildNumber: '1',
        packageName: 'com.example.demo',
      );
      expect(a, equals(b));
    });
  });
}
