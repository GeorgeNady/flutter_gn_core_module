import 'network_failure.dart';

/// Failure indicating a remote operation timed out.
class TimeoutFailure extends NetworkFailure {
  const TimeoutFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
