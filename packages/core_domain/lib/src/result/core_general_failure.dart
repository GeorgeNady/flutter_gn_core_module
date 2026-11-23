part of 'core_result.dart';

final class CoreGeneralFailure<T> extends CoreFailure<T> {
  const CoreGeneralFailure(this.type, {super.message});

  final GeneralNetworkErrorType type;

  @override
  List<Object?> get props => [type, message];
}
