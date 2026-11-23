import 'global_error_event.dart';

/// Receiver half of the global error bus (Interface Segregation Principle).
abstract interface class GlobalErrorReceiver {
  Stream<GlobalErrorEvent> get errors;
}
