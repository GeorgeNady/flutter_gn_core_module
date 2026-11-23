import 'dart:async';

import 'package:flutter/widgets.dart';

import 'active_session_manager.dart';
import 'session_status.dart';

/// Flutter wrapper widget that automatically wires pointer interactions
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
