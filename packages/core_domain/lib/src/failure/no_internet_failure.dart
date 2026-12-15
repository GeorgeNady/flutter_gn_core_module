import 'network_failure.dart';

/// Failure indicating the device has no internet connectivity.
class NoInternetFailure extends NetworkFailure {
  const NoInternetFailure({
    super.message,
    super.code,
    super.cause,
    super.stackTrace,
  });
}
