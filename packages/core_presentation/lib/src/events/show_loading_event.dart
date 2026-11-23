part of 'general_ui_event.dart';

final class ShowLoadingEvent extends GeneralUIEvent {
  const ShowLoadingEvent({this.message});

  final String? message;

  @override
  List<Object?> get props => [message];
}
