import 'dart:async';
import 'dart:convert';

import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/services/notification_service/local_notification_service.dart';
import 'package:bond/core/services/notification_service/notification_destination.dart';
import 'package:bond/core/services/notification_service/notification_navigation.dart';
import 'package:bond/core/services/notification_service/notification_service.dart';
import 'package:bond/core/services/notification_service/notification_tap_handler.dart';
import 'package:bond/features/notifications/data/models/notification_model.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const routes = {
    'product': ProductDetailsRoute.name,
    'category': CategoriesDetailsRoute.name,
    'brand': AllProductsRoute.name,
    'offers': AllOffersRoute.name,
    'product_list': AllProductsRoute.name,
    'external': null,
    'order': null,
    'ticket': null,
  };

  for (final entry in routes.entries) {
    test(
      '${entry.key} resolves from FCM and inbox through the same handler',
      () async {
        final payload = {
          'redirect_type': entry.key,
          'redirect_id': ' 42 ',
          'redirect_url': 'https://example.com/products',
        };
        final push = _Harness()..ready = (inApp: true, token: 'token');
        final inbox = _Harness()..ready = push.ready;
        push.navigation.onPushTap(payload);
        inbox.navigation.onDatabaseTap(
          NotificationModel.fromJson({...payload, 'redirect_id': 42}),
        );
        await push.navigation.flush();
        await inbox.navigation.flush();
        final pushTarget = push.opened.single;
        final inboxTarget = inbox.opened.single;
        switch (entry.key) {
          case 'ticket':
            expect(pushTarget.kind, NotificationDestinationKind.ticket);
            expect(inboxTarget.key, pushTarget.key);
            expect(pushTarget.id, 42);
          case 'order':
            expect(pushTarget.kind, NotificationDestinationKind.order);
            expect(pushTarget.id, 42);
            expect(inboxTarget.kind, NotificationDestinationKind.orderLists);
          default:
            expect(pushTarget.kind, NotificationDestinationKind.banner);
            expect(inboxTarget.key, pushTarget.key);
            expect(
              pushTarget.link!
                  .route(productsTitle: 'Products', brandTitle: 'Brand')
                  ?.routeName,
              entry.value,
            );
            if (entry.key == 'external') {
              expect(pushTarget.link!.uri, Uri.parse(payload['redirect_url']!));
            }
        }
      },
    );
  }

  test('uses only documented paths and prioritizes valid explicit IDs', () {
    NotificationDestination? resolve(Map<String, Object?> data) =>
        NotificationDestination.resolve(data);

    expect(resolve({'redirect_path': '/products/14'})?.id, 14);
    expect(
      resolve({
        'redirect_type': 'category',
        'redirect_path': 'categories/12',
      })?.id,
      12,
    );
    expect(
      resolve({
        'redirect_type': 'product',
        'redirect_id': 6,
        'redirect_path': 'products/99',
      })?.id,
      6,
    );
    expect(
      resolve({'type': 'ticket_replied', 'redirect_id': 7, 'ticket_id': 9})?.id,
      7,
    );
    expect(resolve({'type': 'ticket_replied', 'ticket_id': '9'})?.id, 9);
    expect(
      resolve({'type': 'ticket_status_changed', 'redirect_id': '7'})?.id,
      7,
    );
    expect(resolve({'redirect_type': 'order', 'redirect_id': '3'})?.id, 3);
    for (final path in [
      '//products/14',
      'https://example.com/products/14',
      'products/../14',
      'products/14?next=tickets/3',
      'products/%31',
      'products/14#x',
      'profile',
    ]) {
      expect(resolve({'redirect_path': path}), isNull, reason: path);
    }
    for (final payload in <Map<String, Object?>>[
      {}, // The availability push has no data.
      {'redirect_type': 'product', 'redirect_id': 4.9},
      {'redirect_type': 'product', 'redirect_id': '0x10'},
      {'redirect_type': 'brand', 'redirect_id': -7},
      {
        'redirect_type': 'brand',
        'redirect_id': {},
        'redirect_path': 'products/14',
      },
      {'redirect_type': 'unknown', 'redirect_path': 'offers'},
      {'redirect_type': 'external', 'redirect_url': 'javascript:alert(1)'},
      {'redirect_type': 'external', 'redirect_url': 'https://'},
      {
        'redirect_type': 'external',
        'redirect_url': 'https://other@host.example/',
      },
    ]) {
      expect(resolve(payload), isNull, reason: '$payload');
    }
  });

  test(
    'specialty pushes use the typed order ID and require authentication',
    () {
      for (final (type, destination) in [
        (
          'insurance_order_status_changed',
          NotificationDestinationKind.insuranceOrder,
        ),
        (
          'prescription_order_status_changed',
          NotificationDestinationKind.prescriptionOrder,
        ),
      ]) {
        final target = NotificationDestination.resolve({
          'type': type,
          'order_id': '17',
          'redirect_type': 'order',
          'redirect_id': 93,
          'new_status': 'preparing',
        });
        expect(target?.kind, destination);
        expect(target?.id, 17);
        expect(target?.status, 'preparing');
        expect(target?.requiresLogin, true);
        expect(
          NotificationDestination.resolve({'type': type, 'order_id': ''}),
          isNull,
        );
      }
    },
  );

  test('foreground receipt displays once and waits for a local tap', () async {
    final harness = _Harness()..ready = (inApp: true, token: null);
    final delivery = _Delivery(harness);
    addTearDown(delivery.close);
    await Future.wait([
      delivery.service.initNotification(),
      delivery.service.initNotification(),
    ]);
    delivery.foreground.add(_message);
    await Future<void>.delayed(Duration.zero);
    expect(harness.opened, isEmpty);
    final payload = delivery.local.displayed.single;
    expect(jsonDecode(payload)['data'], _message.data);
    delivery.local.tap!(payload);
    await harness.navigation.flush();
    expect(harness.opened.single.id, 42);

    delivery.background.add(_message);
    await Future<void>.delayed(Duration.zero);
    await harness.navigation.flush();
    expect(harness.opened, hasLength(1));
    expect(delivery.local.initializations, 1);
  });

  test('background FCM tap goes through the unified handler', () async {
    final harness = _Harness()..ready = (inApp: true, token: null);
    final delivery = _Delivery(harness);
    addTearDown(delivery.close);
    await delivery.service.initNotification();
    delivery.background.add(_message);
    await Future<void>.delayed(Duration.zero);
    await harness.navigation.flush();
    expect(harness.opened.single.id, 42);
  });

  for (final localLaunch in [false, true]) {
    test(
      'terminated ${localLaunch ? 'local' : 'FCM'} tap waits for startup and login',
      () async {
        final harness = _Harness();
        const ticket = RemoteMessage(
          messageId: 'cold',
          data: {'redirect_type': 'ticket', 'redirect_id': '9'},
        );
        final delivery = _Delivery(
          harness,
          initial: localLaunch ? null : ticket,
        );
        addTearDown(delivery.close);
        if (localLaunch) {
          delivery.local.launch = NotificationResponse(
            notificationResponseType:
                NotificationResponseType.selectedNotification,
            payload: NotificationTapHandler.localPayload(ticket),
          );
        }
        await delivery.service.initNotification();
        await harness.navigation.flush();
        expect(harness.opened, isEmpty);

        harness.ready = (inApp: false, token: 'restoring');
        await harness.navigation.flush();
        expect(harness.opened, isEmpty);
        harness.ready = (inApp: true, token: null);
        await harness.navigation.flush();
        await harness.navigation.flush();
        expect(harness.loginRequests, 1);
        harness.ready = (inApp: true, token: 'signed-in');
        await harness.navigation.flush();
        expect(harness.opened.single.id, 9);
      },
    );
  }

  test(
    'an expired session retries a pending tap only after a new login',
    () async {
      final harness = _Harness()
        ..ready = (inApp: true, token: 'expired')
        ..result = NotificationOpenResult.sessionExpired;
      harness.navigation.onPushTap({
        'redirect_type': 'order',
        'redirect_id': 2,
      });
      await harness.navigation.flush();
      await harness.navigation.flush();
      expect(harness.opened, hasLength(1));
      harness.ready = (inApp: true, token: 'fresh');
      harness.result = NotificationOpenResult.handled;
      await harness.navigation.flush();
      expect(harness.opened, hasLength(2));
    },
  );

  test(
    'malformed local payloads are ignored and older payloads still work',
    () async {
      final harness = _Harness()..ready = (inApp: true, token: null);
      final handler = NotificationTapHandler(harness.navigation);
      for (final payload in [
        null,
        '',
        'garbled',
        '[21]',
        '{"redirect_type":{}}',
      ]) {
        handler.onLocalTap(payload);
      }
      await harness.navigation.flush();
      expect(harness.opened, isEmpty);
      handler.onLocalTap('{"redirect_type":"offers"}');
      await harness.navigation.flush();
      expect(
        harness.opened.single.link
            ?.route(productsTitle: '', brandTitle: '')
            ?.routeName,
        AllOffersRoute.name,
      );
    },
  );
}

const _message = RemoteMessage(
  messageId: 'product-push',
  notification: RemoteNotification(title: 'Product'),
  data: {
    'redirect_type': 'product',
    'redirect_id': '42',
    'redirect_path': 'products/42',
    'description': 'Full payload',
    'custom': {'sample': true},
  },
);

class _Harness {
  NotificationSession? ready;
  final opened = <NotificationDestination>[];
  int loginRequests = 0;
  NotificationOpenResult result = NotificationOpenResult.handled;

  late final navigation = NotificationNavigation(
    session: () => ready,
    open: (destination, _) async {
      opened.add(destination);
      return result;
    },
    requestLogin: () => loginRequests++,
    schedule: (_) {},
  );
}

class _Delivery {
  _Delivery(this.harness, {this.initial});
  final _Harness harness;
  final RemoteMessage? initial;
  final local = _FakeLocal();
  final foreground = StreamController<RemoteMessage>.broadcast();
  final background = StreamController<RemoteMessage>.broadcast();
  late final service = NotificationService.withTransport(
    navigation: harness.navigation,
    local: local,
    foregroundMessages: foreground.stream,
    openedMessages: background.stream,
    initialMessage: () async => initial,
  );

  Future<void> close() async {
    await foreground.close();
    await background.close();
  }
}

class _FakeLocal extends LocalNotificationService {
  void Function(String?)? tap;
  NotificationResponse? launch;
  int initializations = 0;
  final displayed = <String>[];

  @override
  Future<void> initializeNotification(void Function(String?) onTap) async {
    initializations++;
    tap = onTap;
  }

  @override
  Future<NotificationResponse?> getLaunchResponse() async => launch;

  @override
  Future<void> showRemoteMessage(RemoteMessage message) async {
    displayed.add(NotificationTapHandler.localPayload(message));
  }
}
