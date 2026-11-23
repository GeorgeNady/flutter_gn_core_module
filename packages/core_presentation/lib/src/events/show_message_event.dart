part of 'general_ui_event.dart';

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
