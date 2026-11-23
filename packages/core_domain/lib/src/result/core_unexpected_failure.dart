part of 'core_result.dart';

final class CoreUnexpectedFailure<T> extends CoreFailure<T> {
  const CoreUnexpectedFailure({super.message, this.cause});

  final Object? cause;

  @override
  List<Object?> get props => [message, cause];
}
