part of 'core_result.dart';

final class CoreSuccess<T> extends CoreResult<T> {
  const CoreSuccess({this.data, this.code});

  final T? data;
  final int? code;

  @override
  List<Object?> get props => [data, code];
}
