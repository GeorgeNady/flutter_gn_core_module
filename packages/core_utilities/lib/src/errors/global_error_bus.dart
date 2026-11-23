import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// Event broadcasted across the app for cross-cutting global errors
/// (e.g., session expired, forced upgrade, maintenance mode).
class GlobalErrorEvent extends Equatable {
  const GlobalErrorEvent({
    required this.code,
    this.message,
    this.metadata = const <String, Object?>{},
  });

  final String code;
  final String? message;
  final Map<String, Object?> metadata;

  @override
  List<Object?> get props => [code, message, metadata];
}

/// Sender half of the global error bus (Interface Segregation Principle).
abstract interface class GlobalErrorSender {
  void emitError(GlobalErrorEvent event);
}

/// Receiver half of the global error bus (Interface Segregation Principle).
abstract interface class GlobalErrorReceiver {
  Stream<GlobalErrorEvent> get errors;
}

@lazySingleton
class GlobalErrorBus implements GlobalErrorSender, GlobalErrorReceiver {
  GlobalErrorBus();

  final StreamController<GlobalErrorEvent> _controller =
      StreamController<GlobalErrorEvent>.broadcast();

  @override
  void emitError(GlobalErrorEvent event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  @override
  Stream<GlobalErrorEvent> get errors => _controller.stream;

  @disposeMethod
  Future<void> dispose() => _controller.close();
}
