import 'dart:io';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/config/theme/app_theme.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/enum/order_type.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/presentation/widgets/order_success_dialog.dart';
import 'package:bond/features/orders/presentation/widgets/confirmation/order_receipt.dart';
import 'package:bond/features/orders/presentation/widgets/orders/order_item_card.dart';
import 'package:bond/features/orders/presentation/widgets/order_details/order_details_info.dart';
import 'package:bond/features/orders/presentation/widgets/order_details/details_background.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/empty_cart_design.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final capture = GlobalKey();
  late RootStackRouter router;
  Orders? destination;
  final order = Orders(
    id: 42,
    orderNumber: 'BND-2026-1042',
    status: OrderType.pending,
    total: 1240.75,
    subtotal: 1200.75,
    shippingPrice: 40,
    currency: 'EGP',
    createdAt: DateTime(2026, 11, 18),
  );

  setUpAll(() async {
    final fonts = FontLoader('SomarSans')
      ..addFont(
        rootBundle.load('assets/fonts/somar_sans/SomarSans-Regular.ttf'),
      )
      ..addFont(rootBundle.load('assets/fonts/somar_sans/SomarSans-Bold.ttf'));
    await fonts.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  Future<void> open(
    WidgetTester tester, {
    String locale = 'en',
    bool dark = false,
    bool paid = false,
    bool reduced = false,
    bool settle = true,
    double scale = 1,
    Size size = const Size(390, 844),
    Orders? data,
    Widget? initialBody,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    destination = null;
    router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: 'Harness',
          path: '/',
          initial: true,
          builder: (context, _) => Scaffold(
            body: initialBody != null
                ? ScreenUtilInit(
                    designSize: const Size(390, 844),
                    builder: (_, _) => initialBody,
                  )
                : Center(
                    child: TextButton(
                      onPressed: () => OrderSuccessDialog.show(
                        context: context,
                        order: data ?? order,
                        paymentSuccessful: paid,
                      ),
                      child: const Text('Open'),
                    ),
                  ),
          ),
        ),
        NamedRouteDef(
          name: MainLayoutRoute.name,
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('Home destination')),
        ),
        NamedRouteDef(
          name: OrderDetailsRoute.name,
          path: '/details',
          builder: (_, data) {
            destination = data.argsAs<OrderDetailsRouteArgs>().order;
            return const Scaffold(body: Text('Details destination'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    final language = locale == 'ar' ? Language.arabic : Language.english;
    await tester.pumpWidget(
      RepaintBoundary(
        key: capture,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router.config(),
          locale: Locale(locale),
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: dark
              ? ThemeManger.blackTheme(language: language)
              : ThemeManger.appTheme(language: language),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              disableAnimations: reduced,
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (initialBody != null) return;
    await tester.tap(find.text('Open'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!const bool.fromEnvironment('ORDER_UI_SCREENSHOTS')) return;
    await tester.runAsync(() async {
      final boundary =
          capture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        '/tmp/bond-order-$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  for (final locale in ['en', 'ar']) {
    for (final dark in [false, true]) {
      testWidgets(
        'receipt $locale dark=$dark preserves pending status and backend totals',
        (tester) async {
          await open(tester, locale: locale, dark: dark);
          expect(find.text(S.current.orderPlacedSuccess), findsOneWidget);
          expect(find.text(S.current.paymentSuccess), findsNothing);
          expect(find.text(S.current.underReview), findsOneWidget);
          expect(find.text('1240.75 EGP'), findsOneWidget);
          expect(find.text('#BND-2026-1042'), findsOneWidget);
          expect(
            Directionality.of(tester.element(find.byType(OrderReceipt))),
            locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(tester.takeException(), isNull);
          expect(tester.binding.transientCallbackCount, 0);
          await screenshot(tester, '$locale-${dark ? 'dark' : 'light'}');
        },
      );
    }
  }

  for (final size in [const Size(320, 568), const Size(768, 1024)]) {
    for (final locale in ['en', 'ar']) {
      testWidgets('long receipt $locale $size at 200% remains scrollable', (
        tester,
      ) async {
        await open(
          tester,
          size: size,
          scale: 2,
          locale: locale,
          data: Orders(
            orderNumber: 'BND-2026-VERY-LONG-ORDER-REFERENCE-10420000',
            address:
                'شارع التحرير، القاهرة، المبنى رقم ١٢، الطابق الثالث — Long delivery address',
            total: 0,
            currency: 'EGP',
            paymentStatus: 'pending',
          ),
        );
        expect(find.text('0 EGP'), findsOneWidget);
        await tester.ensureVisible(find.text(S.current.home));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(S.current.home));
        await tester.pumpAndSettle();
        expect(router.stack.map((page) => page.name), [MainLayoutRoute.name]);
      });
    }
  }

  testWidgets('track preserves home stack and the original order object', (
    tester,
  ) async {
    await open(tester);
    await tester.ensureVisible(find.text(S.current.trackOrder));
    await tester.pumpAndSettle();
    await tester.tap(find.text(S.current.trackOrder));
    await tester.pumpAndSettle();
    expect(destination, same(order));
    expect(router.stack.map((page) => page.name), [
      MainLayoutRoute.name,
      OrderDetailsRoute.name,
    ]);
  });

  testWidgets(
    'paid heading requires explicit existing flag; null fields are omitted',
    (tester) async {
      await open(tester, paid: true, reduced: true, data: Orders());
      expect(find.text(S.current.paymentSuccess), findsOneWidget);
      expect(find.byKey(const ValueKey('receipt-total')), findsNothing);
      expect(find.byKey(const ValueKey('receipt-order-number')), findsNothing);
      expect(find.byKey(const ValueKey('receipt-status')), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
      // The existing non-dismissible modal contract remains intact.
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      expect(find.byType(OrderSuccessDialog), findsOneWidget);
    },
  );

  testWidgets(
    'unmounting during entrance disposes animation without delayed work',
    (tester) async {
      await open(tester, settle: false);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  for (final locale in ['ar', 'en']) {
    testWidgets(
      'history and delivery surfaces $locale preserve details navigation',
      (tester) async {
        await open(
          tester,
          locale: locale,
          scale: 1.6,
          size: const Size(320, 568),
          initialBody: SingleChildScrollView(
            child: Column(
              children: [
                const OrderDetailsBackground(),
                OrderDetailsInfo(
                  orders: Orders(
                    address: 'شارع طويل — Long address',
                    notes: 'Delivery note',
                  ),
                ),
                OrderItemCard(order: order, index: 0),
              ],
            ),
          ),
        );
        expect(find.text('Delivery note'), findsOneWidget);
        await tester.ensureVisible(find.text(S.current.details));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(S.current.details));
        await tester.pumpAndSettle();
        expect(destination, same(order));
        expect(router.current.name, OrderDetailsRoute.name);
      },
    );

    testWidgets('empty cart $locale fits a small screen at large text size', (
      tester,
    ) async {
      await open(
        tester,
        locale: locale,
        scale: 2,
        size: const Size(320, 568),
        initialBody: const EmptyCartDesign(),
      );
      expect(find.text(S.current.noCart), findsOneWidget);
      expect(find.text(S.current.emptyCartHint), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(tester.binding.transientCallbackCount, 0);
    });
  }
}
