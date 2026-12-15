import 'core_failure.dart';

/// Failure indicating a remote server error (e.g., HTTP 5xx).
class ServerFailure extends CoreFailure {
  const ServerFailure({
    super.message,
    super.code,
    this.statusCode,
    super.cause,
    super.stackTrace,
  });

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}
