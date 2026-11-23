import 'dart:async';

import 'package:core_utilities/core_utilities.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

/// Lifecycle status of the active user session.
enum SessionStatus {
  idle,
  active,
  expiringSoon,
  expired,
}

/// Configuration for foreground inactivity and background return timeout tracking.
class SessionConfig extends Equatable {
  const SessionConfig({
    this.inactivityTimeout = const Duration(minutes: 15),
    this.warningBeforeExpiry = const Duration(minutes: 1),
    this.backgroundTimeout = const Duration(minutes: 5),
  });

  final Duration inactivityTimeout;
  final Duration warningBeforeExpiry;
  final Duration backgroundTimeout;

  @override
  List<Object?> get props => [
        inactivityTimeout,
        warningBeforeExpiry,
        backgroundTimeout,
      ];
}

/// Tracks user session liveness, inactivity expiration, and background timeouts.
abstract interface class ActiveSessionManager {
  SessionStatus get currentStatus;

  Stream<SessionStatus> get statusStream;

  void startSession({SessionConfig config = const SessionConfig()});

  void recordUserActivity();

  void onAppBackgrounded();

  void onAppResumed();

  void endSession();

  Future<void> dispose();
}

@LazySingleton(as: ActiveSessionManager)
class ActiveSessionManagerImpl implements ActiveSessionManager {
  ActiveSessionManagerImpl(this._timeUtilsProvider);

  final TimeUtilsProvider _timeUtilsProvider;
  final StreamController<SessionStatus> _controller =
      StreamController<SessionStatus>.broadcast();

  SessionConfig _config = const SessionConfig();
  SessionStatus _status = SessionStatus.idle;
  Timer? _warningTimer;
  Timer? _expiryTimer;
  int? _backgroundedAtMillis;

  @override
  SessionStatus get currentStatus => _status;

  @override
  Stream<SessionStatus> get statusStream => _controller.stream;

  @override
  void startSession({SessionConfig config = const SessionConfig()}) {
    _config = config;
    _backgroundedAtMillis = null;
    _setStatus(SessionStatus.active);
    _scheduleTimers();
  }

  @override
  void recordUserActivity() {
    if (_status == SessionStatus.idle || _status == SessionStatus.expired) {
      return;
    }
    _setStatus(SessionStatus.active);
    _scheduleTimers();
  }

  @override
  void onAppBackgrounded() {
    if (_status == SessionStatus.idle || _status == SessionStatus.expired) {
      return;
    }
    _backgroundedAtMillis = _timeUtilsProvider.currentEpochMillis();
    _cancelTimers();
  }

  @override
  void onAppResumed() {
    if (_status == SessionStatus.idle || _status == SessionStatus.expired) {
      return;
    }
    final bgAt = _backgroundedAtMillis;
    _backgroundedAtMillis = null;
    if (bgAt != null) {
      final elapsed = _timeUtilsProvider.currentEpochMillis() - bgAt;
      if (elapsed >= _config.backgroundTimeout.inMilliseconds) {
        _setStatus(SessionStatus.expired);
        return;
      }
    }
    _setStatus(SessionStatus.active);
    _scheduleTimers();
  }

  @override
  void endSession() {
    _cancelTimers();
    _backgroundedAtMillis = null;
    _setStatus(SessionStatus.idle);
  }

  void _scheduleTimers() {
    _cancelTimers();
    final warningDelay = _config.inactivityTimeout - _config.warningBeforeExpiry;
    if (warningDelay > Duration.zero) {
      _warningTimer = Timer(warningDelay, () {
        if (_status == SessionStatus.active) {
          _setStatus(SessionStatus.expiringSoon);
        }
      });
    }
    _expiryTimer = Timer(_config.inactivityTimeout, () {
      _setStatus(SessionStatus.expired);
    });
  }

  void _cancelTimers() {
    _warningTimer?.cancel();
    _warningTimer = null;
    _expiryTimer?.cancel();
    _expiryTimer = null;
  }

  void _setStatus(SessionStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  @override
  @disposeMethod
  Future<void> dispose() async {
    _cancelTimers();
    await _controller.close();
  }
}

/// Flutter-idiomatic wrapper widget that automatically wires pointer interactions
/// and [AppLifecycleListener] pause/resume events into [ActiveSessionManager].
class SessionTimeoutScope extends StatefulWidget {
  const SessionTimeoutScope({
    super.key,
    required this.sessionManager,
    required this.child,
    this.onStatusChanged,
  });

  final ActiveSessionManager sessionManager;
  final void Function(SessionStatus status)? onStatusChanged;
  final Widget child;

  @override
  State<SessionTimeoutScope> createState() => _SessionTimeoutScopeState();
}

class _SessionTimeoutScopeState extends State<SessionTimeoutScope> {
  late final AppLifecycleListener _lifecycleListener;
  StreamSubscription<SessionStatus>? _statusSub;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onPause: widget.sessionManager.onAppBackgrounded,
      onResume: widget.sessionManager.onAppResumed,
    );
    if (widget.onStatusChanged != null) {
      _statusSub = widget.sessionManager.statusStream.listen((status) {
        if (mounted) widget.onStatusChanged?.call(status);
      });
    }
  }

  @override
  void dispose() {
    unawaited(_statusSub?.cancel());
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => widget.sessionManager.recordUserActivity(),
        child: widget.child,
      );
}
