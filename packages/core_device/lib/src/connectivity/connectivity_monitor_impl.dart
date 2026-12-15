import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Flutter `connectivity_plus` + `internet_connection_checker_plus`
/// implementation of `core_utilities`'s [ConnectivityMonitor].
@LazySingleton(as: ConnectivityMonitor)
class ConnectivityMonitorImpl implements ConnectivityMonitor {
  ConnectivityMonitorImpl(
    this._connectivity,
    this._internetConnection,
  );

  final Connectivity _connectivity;
  final InternetConnection _internetConnection;

  @override
  Future<ConnectionStatus> getCurrentStatus() async {
    final results = await _connectivity.checkConnectivity();
    return _mapResults(results);
  }

  @override
  Future<bool> get isConnected async => (await getCurrentStatus()).isConnected;

  @override
  Future<bool> get hasInternetAccess async {
    if (!await isConnected) return false;
    return _internetConnection.hasInternetAccess;
  }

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
