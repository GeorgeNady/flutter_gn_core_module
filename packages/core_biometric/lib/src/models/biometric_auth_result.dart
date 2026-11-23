import 'package:equatable/equatable.dart';

import '../enums/authentication_error_type.dart';

part 'biometric_auth_success.dart';
part 'biometric_auth_failure.dart';

/// Sealed outcome of a biometric authentication attempt.
sealed class BiometricAuthResult extends Equatable {
  const BiometricAuthResult();
}
