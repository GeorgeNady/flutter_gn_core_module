import '../models/network_error.dart';

/// Pluggable strategy translating a backend HTTP error body into a [NetworkError].
///
/// Consuming apps can register a custom implementation to decode proprietary
/// error envelopes (e.g. RFC 7807 Problem Details, GraphQL errors, or custom
/// business code schemas).
abstract interface class ErrorResponseParser {
  NetworkError? parseErrorResponse({
    required int? statusCode,
    required dynamic responseData,
  });
}
