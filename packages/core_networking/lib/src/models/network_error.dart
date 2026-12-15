import 'package:equatable/equatable.dart';

part 'business_network_error.dart';
part 'cancelled_network_error.dart';
part 'client_network_error.dart';
part 'no_internet_network_error.dart';
part 'serialization_network_error.dart';
part 'server_network_error.dart';
part 'ssl_network_error.dart';
part 'timeout_network_error.dart';
part 'unknown_network_error.dart';

/// Backend-agnostic, HTTP-standard sealed hierarchy representing all network errors.
sealed class NetworkError extends Equatable {
  const NetworkError({this.message});

  final String? message;
}
