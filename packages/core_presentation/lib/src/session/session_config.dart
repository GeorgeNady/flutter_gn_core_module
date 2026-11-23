import 'package:equatable/equatable.dart';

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
