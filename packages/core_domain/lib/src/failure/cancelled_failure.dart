import 'core_failure.dart';

/// Failure indicating an operation was explicitly cancelled.
class CancelledFailure extends CoreFailure {
  const CancelledFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
