import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_navigation.dart';

class NotificationTapHandler {
  const NotificationTapHandler(this.navigation);
  final NotificationNavigation navigation;

  void onRemoteTap(RemoteMessage message) {
    navigation.onPushTap(message.data, messageId: message.messageId);
  }

  void onLocalTap(String? payload) {
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! Map) return;
      if (decoded case {
        'data': final Map data,
        'messageId': final String? id,
      }) {
        navigation.onPushTap(data, messageId: id);
      } else {
        // Notifications posted by earlier app versions stored just FCM data.
        navigation.onPushTap(decoded);
      }
    } on FormatException {
      return;
    }
  }

  static String localPayload(RemoteMessage message) =>
      jsonEncode({'data': message.data, 'messageId': message.messageId});
}
