import 'core_failure.dart';

/// Fallback failure for unhandled exceptions or unknown error conditions.
class UnexpectedFailure extends CoreFailure {
  const UnexpectedFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
