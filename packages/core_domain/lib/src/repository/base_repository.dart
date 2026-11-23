import 'package:core_networking/core_networking.dart';

/// Lean, Flutter-idiomatic base repository providing standardized remote/local
/// orchestration, retry logic, typed error propagation, and offline-first streams.
abstract class BaseRepository {
  const BaseRepository();

  /// Executes a remote call, optionally maps [REMOTE] to [DOMAIN], and caches locally.
  Future<RestResult<DOMAIN>> execute<DOMAIN, REMOTE>({
    bool isCacheSupported = false,
    bool shouldFetchFromRemote = true,
    required Future<RestResult<REMOTE>> Function() fetchFromRemote,
    DOMAIN? Function(REMOTE? remote)? mapRemoteToDomain,
    Future<void> Function(DOMAIN? domain)? saveDomainData,
    Future<DOMAIN?> Function()? fetchFromLocal,
  }) async {
    if (!shouldFetchFromRemote) {
      return RestResultSuccess<DOMAIN>(value: await fetchFromLocal?.call());
    }

    final remoteResult = await fetchFromRemote();
    return switch (remoteResult) {
      final RestResultFailure<REMOTE> failure => failure.cast<DOMAIN>(),
      final RestResultSuccess<REMOTE> success => () async {
          final domainModel = mapRemoteToDomain != null
              ? mapRemoteToDomain(success.value)
              : success.value as DOMAIN?;
          if (isCacheSupported || saveDomainData != null) {
            await saveDomainData?.call(domainModel);
          }
          return RestResultSuccess<DOMAIN>(
            code: success.code,
            value: domainModel,
            message: success.message,
          );
        }(),
    };
  }

  /// Executes a remote call with configurable retry attempts and delay.
  Future<RestResult<DOMAIN>> executeWithRetry<DOMAIN, REMOTE>({
    bool isCacheSupported = false,
    bool shouldFetchFromRemote = true,
    required Future<RestResult<REMOTE>> Function() fetchFromRemote,
    DOMAIN? Function(REMOTE? remote)? mapRemoteToDomain,
    Future<void> Function(DOMAIN? domain)? saveDomainData,
    Future<DOMAIN?> Function()? fetchFromLocal,
    int maxRetries = 3,
    Duration retryDelay = const Duration(seconds: 1),
  }) async {
    assert(maxRetries >= 1, 'maxRetries must be at least 1');

    if (!shouldFetchFromRemote) {
      return RestResultSuccess<DOMAIN>(value: await fetchFromLocal?.call());
    }

    RestResultFailure<REMOTE>? lastFailure;
    for (var attempt = 0; attempt < maxRetries; attempt++) {
      final remoteResult = await fetchFromRemote();
      switch (remoteResult) {
        case RestResultSuccess<REMOTE>(:final value, :final code, :final message):
          final domainModel = mapRemoteToDomain != null
              ? mapRemoteToDomain(value)
              : value as DOMAIN?;
          if (isCacheSupported || saveDomainData != null) {
            await saveDomainData?.call(domainModel);
          }
          return RestResultSuccess<DOMAIN>(
            code: code,
            value: domainModel,
            message: message,
          );
        case final RestResultFailure<REMOTE> failure:
          lastFailure = failure;
          if (attempt + 1 < maxRetries) {
            await Future<void>.delayed(retryDelay);
          }
      }
    }

    return lastFailure?.cast<DOMAIN>() ??
        RestResultFailure<DOMAIN>(
          errorType: const OtherNetworkError(OtherNetworkErrorType.otherError),
          errorReason: 'Unknown error during retries',
          exception: const NetworkException('Retry failure'),
        );
  }

  /// Executes a remote call that returns a strongly typed [ERROR] body on failure.
  Future<RestErrorResult<DOMAIN, ERROR>>
      executeWithErrorResult<DOMAIN, REMOTE, ERROR>({
    bool isCacheSupported = false,
    bool shouldFetchFromRemote = true,
    required Future<RestErrorResult<REMOTE, ERROR>> Function() fetchFromRemote,
    DOMAIN? Function(REMOTE? remote)? mapRemoteToDomain,
    Future<void> Function(DOMAIN? domain)? saveDomainData,
    Future<DOMAIN?> Function()? fetchFromLocal,
  }) async {
    if (!shouldFetchFromRemote) {
      return RestErrorResultSuccess<DOMAIN, ERROR>(
        value: await fetchFromLocal?.call(),
      );
    }

    final remoteResult = await fetchFromRemote();
    return switch (remoteResult) {
      final RestErrorResultFailure<REMOTE, ERROR> failure =>
        failure.cast<DOMAIN>(),
      final RestErrorResultSuccess<REMOTE, ERROR> success => () async {
          final domainModel = mapRemoteToDomain != null
              ? mapRemoteToDomain(success.value)
              : success.value as DOMAIN?;
          if (isCacheSupported || saveDomainData != null) {
            await saveDomainData?.call(domainModel);
          }
          return RestErrorResultSuccess<DOMAIN, ERROR>(
            code: success.code,
            value: domainModel,
          );
        }(),
    };
  }

  /// Offline-first stream: emits cached local data immediately, then refreshes from remote.
  ///
  /// When [showDataOnFailure] is `true` and local data was non-null, remote
  /// failures are suppressed so the UI continues displaying cached content.
  Stream<RestResult<DOMAIN>> executeOfflineFirst<DOMAIN, REMOTE>({
    required Future<DOMAIN?> Function() fetchFromLocal,
    Future<bool> Function(DOMAIN? localData)? shouldFetchFromRemote,
    required Future<RestResult<REMOTE>> Function() fetchFromRemote,
    DOMAIN? Function(REMOTE? remote)? mapRemoteToDomain,
    required Future<void> Function(DOMAIN? domain) saveDomainData,
    bool showDataOnFailure = false,
  }) async* {
    final localData = await fetchFromLocal();
    yield RestResultSuccess<DOMAIN>(value: localData);

    final shouldFetch = shouldFetchFromRemote != null
        ? await shouldFetchFromRemote(localData)
        : true;
    if (!shouldFetch) return;

    final remoteResult = await fetchFromRemote();
    switch (remoteResult) {
      case RestResultSuccess<REMOTE>(:final value, :final code, :final message):
        final domainModel = mapRemoteToDomain != null
            ? mapRemoteToDomain(value)
            : value as DOMAIN?;
        await saveDomainData(domainModel);
        final refreshed = await fetchFromLocal();
        yield RestResultSuccess<DOMAIN>(
          code: code,
          value: refreshed ?? domainModel,
          message: message,
        );
      case final RestResultFailure<REMOTE> failure:
        if (!showDataOnFailure || localData == null) {
          yield failure.cast<DOMAIN>();
        }
    }
  }
}
