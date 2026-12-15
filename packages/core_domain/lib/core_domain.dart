/// Pure Dart Clean Architecture innermost domain layer:
/// CoreResult, extensible CoreFailure hierarchy, and CoreUseCase contracts.
library;

export 'src/failure/cache_failure.dart';
export 'src/failure/cancelled_failure.dart';
export 'src/failure/core_failure.dart';
export 'src/failure/forbidden_failure.dart';
export 'src/failure/network_failure.dart';
export 'src/failure/no_internet_failure.dart';
export 'src/failure/not_found_failure.dart';
export 'src/failure/server_failure.dart';
export 'src/failure/timeout_failure.dart';
export 'src/failure/unauthorized_failure.dart';
export 'src/failure/unexpected_failure.dart';
export 'src/failure/validation_failure.dart';
export 'src/result/core_result.dart';
export 'src/use_cases/core_no_params_stream_use_case.dart';
export 'src/use_cases/core_no_params_use_case.dart';
export 'src/use_cases/core_stream_use_case.dart';
export 'src/use_cases/core_use_case.dart';
