import 'core_failure.dart';

/// Failure indicating the caller lacks permission for the requested operation.
class ForbiddenFailure extends CoreFailure {
  const ForbiddenFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
