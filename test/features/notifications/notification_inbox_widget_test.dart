import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/services/notification_service/notification_navigation.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:bond/features/notifications/data/models/notification_model.dart';
import 'package:bond/features/notifications/data/repositories/notification_repository.dart';
import 'package:bond/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:bond/features/notifications/presentation/widgets/notifications_body.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'inbox taps push a typed route during a read request and avoid duplicate pages',
    (tester) async {
      final source = _Inbox();
      final cubit = NotificationsCubit(
        NotificationRepositoryImpl(notificationRemoteDataSource: source),
      );
      final router = _InboxRouter(cubit);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      ApiConfig.isGuest = false;
      ApiConfig.userToken = 'widget-test-session';
      AppRouterHost.current = router;
      addTearDown(() async {
        AppRouterHost.current = null;
        await cubit.close();
        router.dispose();
      });

      await cubit.getAllNotifications();
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 850),
          builder: (_, _) => MaterialApp.router(
            routerConfig: router.config(),
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            locale: const Locale('en'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      await tester.tap(find.text('Back in stock'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(source.tapRead.isCompleted, isFalse);
      expect(source._requests, 2);
      expect(router.stackData.map((page) => page.name), [
        MainLayoutRoute.name,
        ProductDetailsRoute.name,
      ]);
      expect(find.text('Product 42'), findsOneWidget);
      expect(cubit.state.data!.single.isRead, isFalse);
      source.tapRead.completeError(StateError('read request failed'));
      await tester.pump();
      expect(find.text('Product 42'), findsOneWidget);
      expect(cubit.state.data!.single.isRead, isFalse);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      NotificationNavigation.instance.onPushTap({
        'redirect_type': 'product',
        'redirect_id': '42',
      }, messageId: 'same-open-product');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(
        router.stackData.where(
          (route) => route.name == ProductDetailsRoute.name,
        ),
        hasLength(1),
      );
    },
  );

  testWidgets(
    'an ambiguous database order opens the existing order-list entry points',
    (tester) async {
      final router = _OrderFallbackRouter();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      ApiConfig.isGuest = false;
      ApiConfig.userToken = 'widget-test-session';
      AppRouterHost.current = router;
      addTearDown(() {
        AppRouterHost.current = null;
        router.dispose();
      });

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router.config(),
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      unawaited(router.push<void>(const NotificationsRoute()));
      await tester.pumpAndSettle();

      NotificationNavigation.instance.onDatabaseTap(
        NotificationModel.fromJson({
          'redirect_type': 'order',
          'redirect_id': 15,
          'redirect_path': 'orders/15',
        }),
      );
      await tester.pumpAndSettle();
      expect(router.topRoute.name, SettingsRoute.name);
      expect(find.text('Order lists'), findsOneWidget);
    },
  );
}

class _InboxRouter extends AppRouter {
  _InboxRouter(this.cubit);
  final NotificationsCubit cubit;

  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: MainLayoutRoute.name,
      path: '/',
      initial: true,
      builder: (_, _) => Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: const NotificationsBody(),
        ),
      ),
    ),
    NamedRouteDef(
      name: ProductDetailsRoute.name,
      path: '/product',
      builder: (_, data) => Scaffold(
        body: Text(
          'Product ${data.argsAs<ProductDetailsRouteArgs>().product.id}',
        ),
      ),
    ),
  ];
}

class _OrderFallbackRouter extends AppRouter {
  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: MainLayoutRoute.name,
      path: '/',
      initial: true,
      builder: (_, _) => const AutoTabsScaffold(
        routes: [HomeRoute(), SettingsRoute()],
      ),
      children: [
        NamedRouteDef(
          name: HomeRoute.name,
          path: '',
          initial: true,
          builder: (_, _) => const Scaffold(body: Text('Home')),
        ),
        NamedRouteDef(
          name: SettingsRoute.name,
          path: 'settings',
          builder: (_, _) => const Scaffold(body: Text('Order lists')),
        ),
      ],
    ),
    NamedRouteDef(
      name: NotificationsRoute.name,
      path: '/notifications',
      builder: (_, _) => const Scaffold(body: Text('Notifications')),
    ),
  ];
}

class _Inbox implements NotificationRemoteDataSource {
  final tapRead = Completer<void>();
  int _requests = 0;

  @override
  Future<void> markAllAsRead() {
    _requests++;
    if (_requests == 1) return Future.error(StateError('read request failed'));
    return tapRead.future;
  }

  @override
  Future<List<NotificationModel>> getAllNotification() async => [
    NotificationModel(
      id: 'ff6ae705-8723-4d86-8d3f-6c85384f3e03',
      title: 'Back in stock',
      redirectType: 'product',
      redirectId: 42,
      isRead: false,
    ),
  ];

  @override
  Future<String> deleteNotification({required String id}) async => '';
}
