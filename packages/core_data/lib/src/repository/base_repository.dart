import 'package:core_domain/core_domain.dart';
import 'package:core_networking/core_networking.dart';
import 'package:meta/meta.dart';

import '../mappers/default_network_error_to_failure_mapper.dart';
import '../mappers/network_error_to_failure_mapper.dart';

/// Base data-layer repository bridging remote [RestResult] calls and local
/// persistence into domain-layer [CoreResult] outcomes.
abstract class BaseRepository {
  const BaseRepository({
    NetworkErrorToFailureMapper errorMapper =
        const DefaultNetworkErrorToFailureMapper(),
  }) : _errorMapper = errorMapper;

  final NetworkErrorToFailureMapper _errorMapper;

  /// Executes a remote call, maps the DTO to a domain model, optionally
  /// persists the mapped result locally, and converts any [NetworkError]
  /// into a [CoreFailure].
  @protected
  Future<CoreResult<Domain>> executeRemote<Remote, Domain>({
    required Future<RestResult<Remote>> Function() remoteCall,
    required Domain Function(Remote remote) mapper,
    Future<void> Function(Domain data)? saveLocal,
  }) async {
    try {
      final restResult = await remoteCall();
      return switch (restResult) {
        RestResultSuccess<Remote>(:final value) =>
          await _mapAndSave(value, mapper, saveLocal),
        RestResultFailure<Remote>(:final error, :final statusCode) =>
          CoreError<Domain>(
            _errorMapper.map(error, statusCode: statusCode),
          ),
      };
    } on Object catch (error) {
      return CoreError<Domain>(
        UnexpectedFailure(
          message: error.toString(),
          cause: error,
        ),
      );
    }
  }

  /// Reads a value from local storage, returning [CacheFailure] if absent or
  /// if reading throws.
  @protected
  Future<CoreResult<Domain>> executeLocal<Domain>({
    required Future<Domain?> Function() localCall,
    String? notFoundMessage,
  }) async {
    try {
      final cached = await localCall();
      if (cached == null) {
        return CoreError<Domain>(
          CacheFailure(message: notFoundMessage ?? 'Cached entry not found.'),
        );
      }
      return CoreSuccess<Domain>(cached);
    } on Object catch (error) {
      return CoreError<Domain>(
        CacheFailure(message: error.toString()),
      );
    }
  }

  /// Offline-first stream orchestration:
  /// 1. Loads local cache and emits [CoreSuccess] ONLY if a cached value exists.
  /// 2. If no cached value exists (or [shouldFetch] returns `true`), fetches
  ///    from remote, persists locally, and emits the fresh [CoreSuccess] or
  ///    mapped [CoreError].
  @protected
  Stream<CoreResult<Domain>> executeOfflineFirst<Remote, Domain>({
    required Future<Domain?> Function() loadLocal,
    required Future<RestResult<Remote>> Function() fetchRemote,
    required Domain Function(Remote remote) mapper,
    required Future<void> Function(Domain data) saveLocal,
    bool Function(Domain cached)? shouldFetch,
  }) async* {
    Domain? cached;
    try {
      cached = await loadLocal();
    } on Object {
      cached = null;
    }

    if (cached != null) {
      yield CoreSuccess<Domain>(cached);
      if (shouldFetch != null && !shouldFetch(cached)) {
        return;
      }
    }

    yield await executeRemote<Remote, Domain>(
      remoteCall: fetchRemote,
      mapper: mapper,
      saveLocal: saveLocal,
    );
  }

  /// Wraps an arbitrary async data operation, catching exceptions into
  /// [CoreError].
  @protected
  Future<CoreResult<Domain>> executeSafe<Domain>(
    Future<Domain> Function() operation, {
    CoreFailure Function(Object error, StackTrace stackTrace)? onError,
  }) async {
    try {
      return CoreSuccess<Domain>(await operation());
    } on CoreFailure catch (failure) {
      return CoreError<Domain>(failure);
    } on Object catch (error, stackTrace) {
      final failure = onError != null
          ? onError(error, stackTrace)
          : UnexpectedFailure(message: error.toString(), cause: error);
      return CoreError<Domain>(failure);
    }
  }

  Future<CoreResult<Domain>> _mapAndSave<Remote, Domain>(
    Remote value,
    Domain Function(Remote remote) mapper,
    Future<void> Function(Domain data)? saveLocal,
  ) async {
    final mapped = mapper(value);
    if (saveLocal != null) {
      await saveLocal(mapped);
    }
    return CoreSuccess<Domain>(mapped);
  }
}
