import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core_device/core_device.dart';
import 'package:core_networking/core_networking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockConnectivity extends Mock implements Connectivity {}

void main() {
  group('ConnectivityMonitorImpl', () {
    test('maps ConnectivityResult lists into ConnectionStatus', () async {
      final mockConn = _MockConnectivity();
      when(() => mockConn.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.wifi]);

      final monitor = ConnectivityMonitorImpl(mockConn);
      expect(await monitor.getCurrentStatus(), ConnectionStatus.wifi);
      expect(await monitor.isConnected, isTrue);

      when(() => mockConn.checkConnectivity())
          .thenAnswer((_) async => [ConnectivityResult.none]);
      expect(await monitor.getCurrentStatus(), ConnectionStatus.none);
      expect(await monitor.isConnected, isFalse);
    });
  });
}
