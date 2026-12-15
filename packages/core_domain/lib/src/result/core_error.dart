part of 'core_result.dart';

final class CoreError<T> extends CoreResult<T> {
  const CoreError(this.failure);

  final CoreFailure failure;

  @override
  List<Object?> get props => [failure];
}
