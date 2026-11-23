import '../models/error_response.dart';
import '../models/network_error.dart';

/// Pluggable parser mapping cross-cutting backend error codes into [GeneralNetworkError].
abstract interface class GeneralBusinessErrorParser {
  GeneralNetworkError? parse(ErrorResponse errorResponse);
}
