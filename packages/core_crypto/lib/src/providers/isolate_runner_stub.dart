import 'dart:async';

/// Fallback runner for platforms without `dart:isolate` (Web).
Future<T> runCpuBound<T>(FutureOr<T> Function() computation) async =>
    computation();
