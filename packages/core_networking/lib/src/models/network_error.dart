import 'package:equatable/equatable.dart';

import 'general_network_error_type.dart';
import 'network_connection_error_type.dart';
import 'other_network_error_type.dart';

part 'network_connection_error.dart';
part 'business_network_error.dart';
part 'general_network_error.dart';
part 'other_network_error.dart';

/// Sealed hierarchy categorizing transport, server, business, and security errors.
sealed class NetworkError extends Equatable {
  const NetworkError();

  @override
  List<Object?> get props => [];
}
