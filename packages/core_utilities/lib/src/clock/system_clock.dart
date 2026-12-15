import 'package:injectable/injectable.dart';

import 'clock.dart';

/// Default [Clock] implementation backed by [DateTime.now].
@LazySingleton(as: Clock)
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  int currentEpochMillis() => DateTime.now().millisecondsSinceEpoch;
}
