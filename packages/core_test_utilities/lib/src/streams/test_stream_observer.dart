import 'dart:async';

import 'package:core_presentation/core_presentation.dart';
import 'package:core_utilities/core_utilities.dart';

/// Records all values, errors, and completion state emitted by a [Stream].
///
/// Dart equivalent of Kotlin's `TestFlowObserver`.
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

/// Captures one-shot [BaseBloc.sideEffects] during BLoC tests.
class BlocSideEffectCollector<SE extends BaseSideEffect> {
  BlocSideEffectCollector(
    BaseBloc<BaseEvent, SE, BaseState> bloc,
  ) {
    _subscription = bloc.sideEffects.listen(_effects.add);
  }

  late final StreamSubscription<SE> _subscription;
  final List<SE> _effects = <SE>[];

  List<SE> get effects => List<SE>.unmodifiable(_effects);

  Future<void> dispose() => _subscription.cancel();
}

/// Helper for collecting multiple pages sequentially from a [CorePagingSource].
Future<List<Value>> collectPages<Key, Value>(
  CorePagingSource<Key, Value> source, {
  required Key initialKey,
  int pageSize = 20,
  int maxPages = 10,
}) async {
  final collected = <Value>[];
  Key? currentKey = initialKey;
  var pagesLoaded = 0;

  while (currentKey != null && pagesLoaded < maxPages) {
    final result = await source.load(
      PagingLoadParams<Key>(key: currentKey, loadSize: pageSize),
    );
    switch (result) {
      case PagingLoadPage<Key, Value>(:final data, :final nextKey):
        collected.addAll(data);
        currentKey = nextKey;
        pagesLoaded++;
      case PagingLoadError<Key, Value>(:final error):
        throw error;
    }
  }
  return collected;
}
