import 'package:equatable/equatable.dart';

/// Application UI brightness preference.
enum UiMode {
  light,
  dark,
  system,
}

/// Cross-cutting UI events emitted across screens.
sealed class GeneralUIEvent extends Equatable {
  const GeneralUIEvent();

  @override
  List<Object?> get props => [];
}

final class ShowLoadingEvent extends GeneralUIEvent {
  const ShowLoadingEvent({this.message});
  final String? message;

  @override
  List<Object?> get props => [message];
}

final class HideLoadingEvent extends GeneralUIEvent {
  const HideLoadingEvent();
}

final class ShowMessageEvent extends GeneralUIEvent {
  const ShowMessageEvent({
    required this.message,
    this.isError = false,
  });

  final String message;
  final bool isError;

  @override
  List<Object?> get props => [message, isError];
}

final class SessionExpiredEvent extends GeneralUIEvent {
  const SessionExpiredEvent({this.reason});
  final String? reason;

  @override
  List<Object?> get props => [reason];
}

final class NoInternetEvent extends GeneralUIEvent {
  const NoInternetEvent();
}

/// Strategy contract for handling [GeneralUIEvent]s in the UI layer.
abstract interface class GeneralUIEventHandler {
  void handle(GeneralUIEvent event);
}
