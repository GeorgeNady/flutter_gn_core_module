import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

/// Event broadcasted across the app when a cross-cutting global error occurs
/// (e.g., session expired, forced upgrade, maintenance mode, clock skew).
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

/// Sender half of the global error event bus (ISP: producers only depend on this).
abstract interface class GlobalErrorSender {
  void emitError(GlobalErrorEvent event);
}

/// Receiver half of the global error event bus (ISP: UI listeners only depend on this).
abstract interface class GlobalErrorReceiver {
  Stream<GlobalErrorEvent> get errors;
}

/// Broadcast stream implementation shared by [GlobalErrorSender] and [GlobalErrorReceiver].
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
