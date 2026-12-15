import 'package:core_domain/core_domain.dart';
import 'package:core_networking/core_networking.dart';

/// Maps transport-layer [NetworkError] instances into domain-layer [CoreFailure]s.
///
/// Consuming apps can extend [DefaultNetworkErrorToFailureMapper] or register
/// a custom implementation to translate application-specific
/// [BusinessNetworkError] codes into custom [CoreFailure] subclasses.
abstract interface class NetworkErrorToFailureMapper {
  CoreFailure map(NetworkError error, {int? statusCode});
}
