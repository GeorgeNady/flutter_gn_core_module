import 'package:equatable/equatable.dart';

/// Base, OCP-extensible domain failure.
///
/// Consuming apps may extend [CoreFailure] with domain-specific failure types
/// without modifying `core_domain`.
abstract class CoreFailure extends Equatable implements Exception {
  const CoreFailure({
    this.message,
    this.code,
    this.cause,
    this.stackTrace,
  });

  final String? message;
  final String? code;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => [message, code, cause];
}
