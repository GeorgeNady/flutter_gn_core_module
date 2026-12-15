import 'core_failure.dart';

/// Failure indicating authentication is missing, invalid, or expired.
class UnauthorizedFailure extends CoreFailure {
  const UnauthorizedFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
