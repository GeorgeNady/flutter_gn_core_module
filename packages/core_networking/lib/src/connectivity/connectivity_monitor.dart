import 'connection_status.dart';

/// Pure-Dart contract for observing and querying network connectivity.
abstract interface class ConnectivityMonitor {
  Future<ConnectionStatus> getCurrentStatus();

  Future<bool> get isConnected;

  Stream<ConnectionStatus> get onStatusChanged;
}
