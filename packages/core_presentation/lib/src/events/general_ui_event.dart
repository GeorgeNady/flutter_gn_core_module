import 'package:equatable/equatable.dart';

part 'show_loading_event.dart';
part 'hide_loading_event.dart';
part 'show_message_event.dart';
part 'session_expired_event.dart';
part 'no_internet_event.dart';

/// Cross-cutting UI events emitted across screens.
sealed class GeneralUIEvent extends Equatable {
  const GeneralUIEvent();

  @override
  List<Object?> get props => [];
}
