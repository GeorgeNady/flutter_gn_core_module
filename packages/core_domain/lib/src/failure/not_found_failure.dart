import 'core_failure.dart';

/// Failure indicating the requested resource could not be found.
class NotFoundFailure extends CoreFailure {
  const NotFoundFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
