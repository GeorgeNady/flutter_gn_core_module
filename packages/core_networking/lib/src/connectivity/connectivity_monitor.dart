/// Normalized network connectivity status.
enum ConnectionStatus {
  wifi,
  mobile,
  ethernet,
  vpn,
  other,
  none;

  bool get isConnected => this != ConnectionStatus.none;
}

/// Pure-Dart contract for observing and querying network connectivity.
///
/// Bound to `connectivity_plus` in `core_device` (or any custom implementation).
abstract interface class ConnectivityMonitor {
  Future<ConnectionStatus> getCurrentStatus();

  Future<bool> get isConnected;

  Stream<ConnectionStatus> get onStatusChanged;
}
