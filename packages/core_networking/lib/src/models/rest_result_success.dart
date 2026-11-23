part of 'rest_result.dart';

final class RestResultSuccess<T> extends RestResult<T> {
  const RestResultSuccess({
    this.code,
    this.value,
    this.message,
  });

  final int? code;
  final T? value;
  final String? message;

  @override
  List<Object?> get props => [code, value, message];
}
