import 'core_failure.dart';

/// Generic network transport failure.
class NetworkFailure extends CoreFailure {
  const NetworkFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
