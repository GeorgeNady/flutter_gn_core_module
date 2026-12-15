import 'package:equatable/equatable.dart';

/// Retry policy configuration wired into `dio_smart_retry` by [DioFactory].
class RetryConfig extends Equatable {
  const RetryConfig({
    this.retries = 3,
    this.retryDelays = const <Duration>[
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ],
    this.retryableExtraStatuses = const <int>{},
    this.ignoreRetryEvaluatorExceptions = false,
  });

  final int retries;
  final List<Duration> retryDelays;
  final Set<int> retryableExtraStatuses;
  final bool ignoreRetryEvaluatorExceptions;

  @override
  List<Object?> get props => [
        retries,
        retryDelays,
        retryableExtraStatuses,
        ignoreRetryEvaluatorExceptions,
      ];
}
