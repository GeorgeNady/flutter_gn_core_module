import 'package:core_networking/core_networking.dart';

import 'core_result.dart';

/// Maps a [RestResultFailure] business error into a domain-specific [CoreFailure].
abstract interface class ErrorMapper {
  CoreFailure<T> mapError<T>(RestResultFailure<dynamic> failure);
}
