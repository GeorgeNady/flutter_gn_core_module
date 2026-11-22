import 'dart:async';

import 'package:injectable/injectable.dart';

/// Contract for a reusable countdown timer emitting remaining [Duration] ticks.
abstract interface class CountDownTimerProvider {
  Stream<Duration> start({
    required Duration duration,
    Duration interval = const Duration(seconds: 1),
  });
}

@LazySingleton(as: CountDownTimerProvider)
class CountDownTimerProviderImpl implements CountDownTimerProvider {
  const CountDownTimerProviderImpl();

  @override
  Stream<Duration> start({
    required Duration duration,
    Duration interval = const Duration(seconds: 1),
  }) {
    if (duration <= Duration.zero) {
      return Stream<Duration>.value(Duration.zero);
    }

    late final StreamController<Duration> controller;
    Timer? timer;
    var remaining = duration;

    controller = StreamController<Duration>(
      onListen: () {
        controller.add(remaining);
        timer = Timer.periodic(interval, (t) {
          remaining -= interval;
          if (remaining <= Duration.zero) {
            if (!controller.isClosed) {
              controller.add(Duration.zero);
              unawaited(controller.close());
            }
            t.cancel();
          } else if (!controller.isClosed) {
            controller.add(remaining);
          }
        });
      },
      onCancel: () {
        timer?.cancel();
      },
    );

    return controller.stream;
  }
}
