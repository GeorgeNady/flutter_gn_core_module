import 'session_config.dart';
import 'session_status.dart';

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
