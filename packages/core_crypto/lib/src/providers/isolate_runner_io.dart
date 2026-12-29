import 'dart:async';
import 'dart:isolate';

/// Runs CPU-intensive work on a background isolate (Mobile, Desktop, VM).
Future<T> runCpuBound<T>(FutureOr<T> Function() computation) =>
    Isolate.run(computation);
