import 'dart:async';

import '../connectivity/connection_status.dart';
import '../connectivity/connectivity_monitor.dart';

/// Controllable [ConnectivityMonitor] fake for unit tests.
class FakeConnectivityMonitor implements ConnectivityMonitor {
  FakeConnectivityMonitor({
    ConnectionStatus initialStatus = ConnectionStatus.wifi,
    bool? hasInternetAccess,
  })  : _status = initialStatus,
        _hasInternetAccess = hasInternetAccess ?? initialStatus.isConnected;

  ConnectionStatus _status;
  bool _hasInternetAccess;
  final StreamController<ConnectionStatus> _controller =
      StreamController<ConnectionStatus>.broadcast();

  void setStatus(ConnectionStatus status, {bool? hasInternetAccess}) {
    _status = status;
    _hasInternetAccess = hasInternetAccess ?? status.isConnected;
    if (!_controller.isClosed) _controller.add(status);
  }

  @override
  Future<ConnectionStatus> getCurrentStatus() async => _status;

  @override
  Future<bool> get isConnected async => _status.isConnected;

  @override
  Future<bool> get hasInternetAccess async => _hasInternetAccess;

  @override
  Stream<ConnectionStatus> get onStatusChanged => _controller.stream;

  Future<void> dispose() => _controller.close();
}
