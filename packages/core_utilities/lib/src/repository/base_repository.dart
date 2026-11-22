import 'dart:async';

import '../network/enums/network_error.dart';
import '../network/models/core_response.dart';
import '../network/network_exception.dart';
import '../network/rest_error_result.dart';
import '../network/rest_result.dart';

/// Base contract for repositories providing consistent remote/local execution,
/// retry semantics, typed error handling, and offline-first reactive streams.
abstract class BaseRepository {
  const BaseRepository();

  /// Executes a remote call returning [CoreResponse] and maps it to [DOMAIN].
  Future<RestResult<DOMAIN>> executeCoreResponse<DOMAIN, REMOTE>({
    bool isCacheSupported = false,
    bool shouldFetchFromRemote = true,
    required Future<RestResult<CoreResponse<REMOTE>>> Function()
        fetchFromRemote,
    DOMAIN? Function(REMOTE? remote, int? code)? mapRemoteToDomain,
    Future<void> Function(DOMAIN? domain)? saveDomainData,
    Future<DOMAIN?> Function()? fetchFromLocal,
  }) async {
    if (!shouldFetchFromRemote) {
      return RestResultSuccess<DOMAIN>(value: await fetchFromLocal?.call());
    }

    final remoteResult = await fetchFromRemote();
    return switch (remoteResult) {
      final RestResultFailure<CoreResponse<REMOTE>> failure =>
        failure.cast<DOMAIN>(),
      final RestResultSuccess<CoreResponse<REMOTE>> success => () async {
          final domainModel = mapRemoteToDomain?.call(
            success.value?.data,
            success.value?.code,
          );
          if (isCacheSupported || saveDomainData != null) {
            await saveDomainData?.call(domainModel);
          }
          return RestResultSuccess<DOMAIN>(
            code: success.value?.code ?? success.code,
            value: domainModel,
            message: success.value?.message?.text ?? success.message,
          );
        }(),
    };
  }

  /// Executes a remote call returning [REMOTE] and maps it to [DOMAIN].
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
          final domainModel = mapRemoteToDomain?.call(success.value);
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
          final domainModel = mapRemoteToDomain?.call(value);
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
  Future<RestErrorResult<DOMAIN, ERROR>> executeWithErrorResult<DOMAIN, REMOTE, ERROR>({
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
          final domainModel = mapRemoteToDomain?.call(success.value);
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

  /// Executes a remote call and returns [DOMAIN] directly, delegating failure to [handleFailure].
  Future<DOMAIN?> executeNonResult<DOMAIN, REMOTE>({
    bool isCacheSupported = false,
    bool shouldFetchFromRemote = true,
    required Future<RestResult<REMOTE>> Function() fetchFromRemote,
    DOMAIN? Function(REMOTE? remote)? mapRemoteToDomain,
    Future<void> Function(DOMAIN? domain)? saveDomainData,
    Future<DOMAIN?> Function()? fetchFromLocal,
    required Future<DOMAIN?> Function(RestResultFailure<REMOTE> failure)
        handleFailure,
  }) async {
    if (!shouldFetchFromRemote) {
      return fetchFromLocal?.call();
    }

    final remoteResult = await fetchFromRemote();
    return switch (remoteResult) {
      final RestResultFailure<REMOTE> failure => handleFailure(failure),
      final RestResultSuccess<REMOTE> success => () async {
          final domainModel = mapRemoteToDomain?.call(success.value);
          if (isCacheSupported || saveDomainData != null) {
            await saveDomainData?.call(domainModel);
          }
          return domainModel;
        }(),
    };
  }

  /// Executes a remote call returning [CoreResponse] without transforming [REMOTE].
  Future<RestResult<REMOTE>> executeCoreResponseNonMapping<REMOTE>({
    required Future<RestResult<CoreResponse<REMOTE>>> Function()
        fetchFromRemote,
  }) async {
    final remoteResult = await fetchFromRemote();
    return switch (remoteResult) {
      final RestResultFailure<CoreResponse<REMOTE>> failure =>
        failure.cast<REMOTE>(),
      final RestResultSuccess<CoreResponse<REMOTE>> success =>
        RestResultSuccess<REMOTE>(
          code: success.value?.code ?? success.code,
          value: success.value?.data,
          message: success.value?.message?.text ?? success.message,
        ),
    };
  }

  /// Executes a remote call without mapping [REMOTE], optionally running [onSuccess].
  Future<RestResult<REMOTE>> executeNonMapping<REMOTE>({
    required Future<RestResult<REMOTE>> Function() fetchFromRemote,
    Future<void> Function(REMOTE? value)? onSuccess,
  }) async {
    final remoteResult = await fetchFromRemote();
    if (remoteResult is RestResultSuccess<REMOTE>) {
      await onSuccess?.call(remoteResult.value);
    }
    return remoteResult;
  }

  /// Offline-first stream: emits cached data immediately, then refreshes from remote.
  ///
  /// When [showDataOnFailure] is `true` and local data was non-null, remote
  /// failures are suppressed so the UI continues showing cached content.
  Stream<RestResult<DOMAIN>> executeOfflineFirstFlow<DOMAIN, REMOTE>({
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
        final domainModel = mapRemoteToDomain?.call(value);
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

  /// Offline-first stream variant for APIs wrapped in [CoreResponse].
  Stream<RestResult<DOMAIN>> executeCoreResponseOfflineFirstFlow<DOMAIN, REMOTE>({
    required Future<DOMAIN?> Function() fetchFromLocal,
    Future<bool> Function(DOMAIN? localData)? shouldFetchFromRemote,
    required Future<RestResult<CoreResponse<REMOTE>>> Function()
        fetchFromRemote,
    DOMAIN? Function(REMOTE? remote, int? code)? mapRemoteToDomain,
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
      case RestResultSuccess<CoreResponse<REMOTE>>(
          :final value,
          :final code,
          :final message
        ):
        final domainModel = mapRemoteToDomain?.call(value?.data, value?.code);
        await saveDomainData(domainModel);
        final refreshed = await fetchFromLocal();
        yield RestResultSuccess<DOMAIN>(
          code: value?.code ?? code,
          value: refreshed ?? domainModel,
          message: value?.message?.text ?? message,
        );
      case final RestResultFailure<CoreResponse<REMOTE>> failure:
        if (!showDataOnFailure || localData == null) {
          yield failure.cast<DOMAIN>();
        }
    }
  }
}
