import 'package:core_networking/core_networking.dart';
import 'package:equatable/equatable.dart';

part 'core_success.dart';
part 'core_failure.dart';
part 'core_network_failure.dart';
part 'core_unauthorized_failure.dart';
part 'core_timeout_failure.dart';
part 'core_no_internet_failure.dart';
part 'core_waf_blocked_failure.dart';
part 'core_business_failure.dart';
part 'core_general_failure.dart';
part 'core_unexpected_failure.dart';

/// Unified domain-layer sealed result returned by repositories and use cases.
sealed class CoreResult<T> extends Equatable {
  const CoreResult();

  bool get isSuccess => this is CoreSuccess<T>;
  bool get isFailure => this is CoreFailure<T>;

  T? get dataOrNull => switch (this) {
        CoreSuccess<T>(:final data) => data,
        CoreFailure<T>() => null,
      };

  R fold<R>({
    required R Function(T? data) onSuccess,
    required R Function(CoreFailure<T> failure) onFailure,
  }) =>
      switch (this) {
        CoreSuccess<T>(:final data) => onSuccess(data),
        final CoreFailure<T> failure => onFailure(failure),
      };

  CoreResult<R> map<R>(R? Function(T? data) transform) => switch (this) {
        CoreSuccess<T>(:final data, :final code) => CoreSuccess<R>(
            data: transform(data),
            code: code,
          ),
        final CoreFailure<T> failure => failure.cast<R>(),
      };
}
