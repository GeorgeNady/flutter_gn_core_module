import 'dart:async';

/// Records all values, errors, and completion state emitted by a [Stream].
class TestStreamObserver<T> {
  TestStreamObserver(Stream<T> stream) {
    _subscription = stream.listen(
      _values.add,
      onError: _errors.add,
      onDone: () => _isDone = true,
    );
  }

  late final StreamSubscription<T> _subscription;
  final List<T> _values = <T>[];
  final List<Object> _errors = <Object>[];
  bool _isDone = false;

  List<T> get values => List<T>.unmodifiable(_values);
  List<Object> get errors => List<Object>.unmodifiable(_errors);
  bool get isDone => _isDone;

  Future<void> dispose() => _subscription.cancel();
}
