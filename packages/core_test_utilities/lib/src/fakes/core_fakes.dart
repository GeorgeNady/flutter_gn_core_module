import 'dart:async';

import 'package:core_persistence/core_persistence.dart';
import 'package:core_screen_name_provider/core_screen_name_provider.dart';
import 'package:core_utilities/core_utilities.dart';

/// Deterministic controllable clock for testing TTLs, rate limiters, and session timeouts.
class FakeTimeUtilsProvider extends TimeUtilsProviderImpl {
  FakeTimeUtilsProvider({DateTime? initialTime})
      : _currentTime = initialTime ?? DateTime.utc(2026, 1, 1, 12);

  DateTime _currentTime;

  void advance(Duration delta) {
    _currentTime = _currentTime.add(delta);
  }

  void setNow(DateTime dateTime) {
    _currentTime = dateTime;
  }

  @override
  DateTime now() => _currentTime;

  @override
  DateTime nowUtc() => _currentTime.toUtc();

  @override
  int currentEpochMillis() => _currentTime.millisecondsSinceEpoch;
}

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
    if (!_controller.isClosed) {
      _controller.add(status);
    }
  }

  @override
  Future<ConnectionStatus> getCurrentStatus() async => _status;

  @override
  Future<bool> get isConnected async => _status.isConnected;

  @override
  Stream<ConnectionStatus> get onStatusChanged => _controller.stream;

  Future<void> dispose() => _controller.close();
}

/// Simple in-memory [ScreenNameProvider] fake.
class FakeScreenNameProvider extends ScreenNameProviderImpl {}

/// Controllable in-memory [CachingManager] backed by [FakeTimeUtilsProvider].
class FakeCachingManager extends InMemoryCachingManagerImpl {
  FakeCachingManager({FakeTimeUtilsProvider? clock})
      : super(clock ?? FakeTimeUtilsProvider());
}
