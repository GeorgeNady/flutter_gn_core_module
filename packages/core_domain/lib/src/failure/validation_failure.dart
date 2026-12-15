import 'core_failure.dart';

/// Failure indicating invalid input or field-level validation errors.
class ValidationFailure extends CoreFailure {
  const ValidationFailure({
    super.message,
    super.code,
    this.fieldErrors = const <String, String>{},
    super.cause,
    super.stackTrace,
  });

  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}
