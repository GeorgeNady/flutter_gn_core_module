part of 'general_ui_event.dart';

final class SessionExpiredEvent extends GeneralUIEvent {
  const SessionExpiredEvent({this.reason});

  final String? reason;

  @override
  List<Object?> get props => [reason];
}
