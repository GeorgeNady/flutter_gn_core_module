import 'package:equatable/equatable.dart';

/// Vendor-agnostic push notification payload.
class PushNotificationMessage extends Equatable {
  const PushNotificationMessage({
    this.id,
    this.title,
    this.body,
    this.data = const <String, dynamic>{},
  });

  final String? id;
  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  @override
  List<Object?> get props => [id, title, body, data];
}

/// Pure vendor-agnostic contract for push notification providers
/// (FCM, OneSignal, APNs, Huawei Push, etc.).
///
/// Consuming apps bind their chosen provider implementation in DI without
/// coupling `core_utilities` to Firebase or any specific SDK.
abstract interface class PushNotificationManager {
  Future<void> initialize();

  Future<String?> getToken();

  Stream<String> get onTokenRefresh;

  Stream<PushNotificationMessage> get onMessage;

  Stream<PushNotificationMessage> get onMessageOpenedApp;

  Future<void> subscribeToTopic(String topic);

  Future<void> unsubscribeFromTopic(String topic);
}
