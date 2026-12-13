import 'package:firebase_messaging/firebase_messaging.dart';
import 'local_notification_service.dart';
import 'notification_handling.dart';
import 'ticket_notifications.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {}

class NotificationService {
  Future<String?> getDeviceToken() async {
    return await FirebaseMessaging.instance.getToken();
  }

  Future<void> initNotification() async {
    await LocalNotificationService().initializeNotification();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    print("-------------------");
    FirebaseMessaging.onMessage.listen((event) async {
      if (TicketNotifications.shouldSuppressForeground(event.data)) return;
      await showNotification(event);
    });
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      TicketNotifications.openFromData(message.data);
    });
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      TicketNotifications.remember(initial.data);
      TicketNotifications.flush();
    }
  }
}
