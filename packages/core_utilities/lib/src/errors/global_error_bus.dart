import 'dart:async';

import 'package:injectable/injectable.dart';

import 'global_error_event.dart';
import 'global_error_receiver.dart';
import 'global_error_sender.dart';

@lazySingleton
class GlobalErrorBus implements GlobalErrorSender, GlobalErrorReceiver {
  GlobalErrorBus();

  final StreamController<GlobalErrorEvent> _controller =
      StreamController<GlobalErrorEvent>.broadcast();

  @override
  void emitError(GlobalErrorEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  @override
  Stream<GlobalErrorEvent> get errors => _controller.stream;

  @disposeMethod
  Future<void> dispose() => _controller.close();
}
