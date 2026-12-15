import 'connection_status.dart';

/// Pure-Dart network connectivity contract implemented by platform layers (e.g. `core_device`).
abstract interface class ConnectivityMonitor {
  Future<ConnectionStatus> getCurrentStatus();

  /// Returns `true` when an active network interface is available.
  Future<bool> get isConnected;

  /// Returns `true` when actual internet reachability is confirmed.
  Future<bool> get hasInternetAccess;

  Stream<ConnectionStatus> get onStatusChanged;
}
