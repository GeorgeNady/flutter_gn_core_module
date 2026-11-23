import 'global_error_event.dart';

/// Sender half of the global error bus (Interface Segregation Principle).
abstract interface class GlobalErrorSender {
  void emitError(GlobalErrorEvent event);
}
