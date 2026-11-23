import 'general_ui_event.dart';

/// Strategy contract for handling [GeneralUIEvent]s in the UI layer.
abstract interface class GeneralUIEventHandler {
  void handle(GeneralUIEvent event);
}
