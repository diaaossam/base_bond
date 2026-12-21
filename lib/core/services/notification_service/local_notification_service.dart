import 'dart:async';
import 'dart:math';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notification_tap_handler.dart';

class LocalNotificationService {
  LocalNotificationService();

  final _localNotificationService = FlutterLocalNotificationsPlugin();

  Future<void> initializeNotification(void Function(String?) onTap) async {
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('ic_notification');
    DarwinInitializationSettings iosInitialization =
        const DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    final InitializationSettings settings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitialization,
    );

    await _localNotificationService.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );
    unawaited(_requestPermission());
  }

  Future<void> _requestPermission() async {
    try {
      await _localNotificationService
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _localNotificationService
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } on Exception {
      // Permission prompts are independent of reading launch details.
    }
  }

  Future<NotificationResponse?> getLaunchResponse() async {
    final launch = await _localNotificationService
        .getNotificationAppLaunchDetails();
    return launch?.didNotificationLaunchApp == true
        ? launch?.notificationResponse
        : null;
  }

  Future<NotificationDetails> _notificationDetails() async {
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          "high_importance_channel",
          "High Importance Notifications",
          channelDescription: "channelDescription",
          playSound: true,
          priority: Priority.max,
          channelShowBadge: true,
          importance: Importance.max,
          enableVibration: true,
        );
    DarwinNotificationDetails darwinNotificationDetails =
        const DarwinNotificationDetails();
    return NotificationDetails(
      android: androidNotificationDetails,
      iOS: darwinNotificationDetails,
    );
  }

  Future<void> showRemoteMessage(RemoteMessage message) async {
    final title = message.notification?.title;
    if (title == null || title.isEmpty) return;
    await _localNotificationService.show(
      Random().nextInt(1 << 31),
      title,
      message.notification?.body ?? '',
      await _notificationDetails(),
      payload: NotificationTapHandler.localPayload(message),
    );
  }
}
