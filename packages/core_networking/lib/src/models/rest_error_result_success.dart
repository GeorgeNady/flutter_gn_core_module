part of 'rest_error_result.dart';

final class RestErrorResultSuccess<T, E> extends RestErrorResult<T, E> {
  const RestErrorResultSuccess({this.code, this.value});

  final int? code;
  final T? value;

  @override
  List<Object?> get props => [code, value];
}
