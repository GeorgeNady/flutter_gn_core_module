part of 'core_result.dart';

final class CoreSuccess<T> extends CoreResult<T> {
  const CoreSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}
