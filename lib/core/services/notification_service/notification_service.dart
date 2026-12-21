import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'local_notification_service.dart';
import 'notification_navigation.dart';
import 'notification_tap_handler.dart';
import 'ticket_notifications.dart';

class NotificationService {
  factory NotificationService() => _instance;

  NotificationService.withTransport({
    required this.navigation,
    required this.local,
    required this.foregroundMessages,
    required this.openedMessages,
    required this.initialMessage,
  });

  static final _instance = NotificationService.withTransport(
    navigation: NotificationNavigation.instance,
    local: LocalNotificationService(),
    foregroundMessages: FirebaseMessaging.onMessage,
    openedMessages: FirebaseMessaging.onMessageOpenedApp,
    initialMessage: () => FirebaseMessaging.instance.getInitialMessage(),
  );

  final NotificationNavigation navigation;
  final LocalNotificationService local;
  final Stream<RemoteMessage> foregroundMessages;
  final Stream<RemoteMessage> openedMessages;
  final Future<RemoteMessage?> Function() initialMessage;
  Future<void>? _initialization;

  Future<String?> getDeviceToken() => FirebaseMessaging.instance.getToken();

  Future<void> initNotification() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    final transport = NotificationTapHandler(navigation);

    openedMessages.listen(transport.onRemoteTap);
    final localReady = _attempt(
      () => local.initializeNotification(transport.onLocalTap),
    );
    foregroundMessages.listen((message) {
      if (TicketNotifications.shouldSuppressForeground(message.data)) return;
      unawaited(
        _attempt(() async {
          await localReady;
          await local.showRemoteMessage(message);
        }),
      );
    });

    await Future.wait([
      _attempt(() async {
        final message = await initialMessage();
        if (message != null) transport.onRemoteTap(message);
      }),
      _attempt(() async {
        await localReady;
        final response = await local.getLaunchResponse();
        if (response != null) transport.onLocalTap(response.payload);
      }),
    ]);
  }

  Future<void> _attempt(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (error, stack) {
      debugPrint('Notification service failed: ${error.runtimeType}\n$stack');
    }
  }
}
