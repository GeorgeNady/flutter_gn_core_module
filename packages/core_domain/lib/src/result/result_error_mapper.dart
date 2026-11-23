import 'package:core_networking/core_networking.dart';

import 'core_result.dart';

/// Maps a typed [RestErrorResultFailure] into a domain-specific [CoreFailure].
abstract interface class ResultErrorMapper<E> {
  CoreFailure<T> mapError<T>(RestErrorResultFailure<dynamic, E> failure);
}
