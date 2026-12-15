import 'core_failure.dart';

/// Failure indicating a local storage or cache read/write failure.
class CacheFailure extends CoreFailure {
  const CacheFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
