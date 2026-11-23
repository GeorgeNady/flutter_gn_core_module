import 'dart:async';

import 'package:core_networking/core_networking.dart';

/// Controllable in-memory [ConnectivityMonitor] fake.
class FakeConnectivityMonitor implements ConnectivityMonitor {
  FakeConnectivityMonitor({
    ConnectionStatus initialStatus = ConnectionStatus.wifi,
  }) : _status = initialStatus;

  ConnectionStatus _status;
  final StreamController<ConnectionStatus> _controller =
      StreamController<ConnectionStatus>.broadcast();

  void setStatus(ConnectionStatus status) {
    _status = status;
    if (!_controller.isClosed) _controller.add(status);
  }

  @override
  Future<ConnectionStatus> getCurrentStatus() async => _status;

  @override
  Future<bool> get isConnected async => _status.isConnected;

  @override
  Stream<ConnectionStatus> get onStatusChanged => _controller.stream;

  Future<void> dispose() => _controller.close();
}
