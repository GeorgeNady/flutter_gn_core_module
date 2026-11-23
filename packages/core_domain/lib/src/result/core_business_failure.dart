part of 'core_result.dart';

final class CoreBusinessFailure<T> extends CoreFailure<T> {
  const CoreBusinessFailure({
    this.code,
    super.message,
    this.errorData,
  });

  final String? code;
  final Object? errorData;

  @override
  List<Object?> get props => [code, message, errorData];
}
