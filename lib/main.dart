import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/services/notification_service/notification_service.dart';
import 'initialization.dart';

Future<void> main() async {
  await initializeApp();
  runApp(const AppRestart());
  unawaited(_initializeNotifications());
}

Future<void> _initializeNotifications() async {
  try {
    await NotificationService().initNotification();
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );
  }
}
