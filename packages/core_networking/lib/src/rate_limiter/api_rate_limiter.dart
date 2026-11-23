import 'package:core_utilities/core_utilities.dart';
import 'package:injectable/injectable.dart';

/// Prevents redundant API calls for a given endpoint key within a cooldown window.
abstract interface class ApiRateLimiter {
  bool shouldFetch(String key, Duration timeout);

  void markFetched(String key);

  void reset(String key);

  void resetAll();
}

@LazySingleton(as: ApiRateLimiter)
class ApiRateLimiterImpl implements ApiRateLimiter {
  ApiRateLimiterImpl(this._timeUtilsProvider);

  final TimeUtilsProvider _timeUtilsProvider;
  final Map<String, int> _timestamps = <String, int>{};

  @override
  bool shouldFetch(String key, Duration timeout) {
    final lastFetched = _timestamps[key];
    final now = _timeUtilsProvider.currentEpochMillis();
    if (lastFetched == null || now - lastFetched >= timeout.inMilliseconds) {
      _timestamps[key] = now;
      return true;
    }
    return false;
  }

  @override
  void markFetched(String key) {
    _timestamps[key] = _timeUtilsProvider.currentEpochMillis();
  }

  @override
  void reset(String key) {
    _timestamps.remove(key);
  }

  @override
  void resetAll() {
    _timestamps.clear();
  }
}
