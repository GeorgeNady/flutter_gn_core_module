/// Fallback runner for platforms without `dart:isolate` (Web).
Future<T> runCpuBound<T>(T Function() computation) async => computation();
