import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core_networking/core_networking.dart';
import 'package:injectable/injectable.dart';

/// Flutter `connectivity_plus` implementation of `core_networking`'s [ConnectivityMonitor].
@LazySingleton(as: ConnectivityMonitor)
class ConnectivityMonitorImpl implements ConnectivityMonitor {
  ConnectivityMonitorImpl(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<ConnectionStatus> getCurrentStatus() async {
    final results = await _connectivity.checkConnectivity();
    return _mapResults(results);
  }

  @override
  Future<bool> get isConnected async => (await getCurrentStatus()).isConnected;

  @override
  Stream<ConnectionStatus> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(_mapResults).distinct();

  ConnectionStatus _mapResults(List<ConnectivityResult> results) {
    if (results.isEmpty || results.every((r) => r == ConnectivityResult.none)) {
      return ConnectionStatus.none;
    }
    if (results.contains(ConnectivityResult.wifi)) return ConnectionStatus.wifi;
    if (results.contains(ConnectivityResult.ethernet)) {
      return ConnectionStatus.ethernet;
    }
    if (results.contains(ConnectivityResult.mobile)) {
      return ConnectionStatus.mobile;
    }
    if (results.contains(ConnectivityResult.vpn)) return ConnectionStatus.vpn;
    return ConnectionStatus.other;
  }
}
