import 'dart:io';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/config/theme/app_theme.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/presentation/widget/home/banner/home_banner_popup_dialog.dart';
import 'package:bond/features/main/presentation/widget/home/banner/popup_campaign_artwork.dart';
import 'package:bond/features/main/presentation/widget/home/banner/popup_campaign_content.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('SomarSans');
    for (final weight in ['Regular', 'Bold', 'ExtraBold', 'Black']) {
      font.addFont(
        rootBundle.load('assets/fonts/somar_sans/SomarSans-$weight.ttf'),
      );
    }
    await font.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  late RootStackRouter router;
  bool? result;
  AllProductsRouteArgs? destination;
  final capture = GlobalKey();

  Future<void> show(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    String locale = 'en',
    double scale = 1,
    bool reduceMotion = false,
    bool dark = false,
    BannersModel? banner,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    result = null;
    destination = null;
    router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: 'Harness',
          path: '/',
          initial: true,
          builder: (context, data) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  result = await HomeBannerPopupDialog.show(
                    context: context,
                    banner:
                        banner ??
                        BannersModel(
                          title: 'parkville',
                          description: 'discount 30%',
                          ids: [7, 12],
                        ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        NamedRouteDef(
          name: AllProductsRoute.name,
          path: '/products',
          builder: (_, data) {
            destination = data.argsAs<AllProductsRouteArgs>();
            return const Scaffold(body: Text('Destination'));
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
              disableAnimations: reduceMotion,
              padding: const EdgeInsets.only(top: 24, bottom: 34),
            ),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final context = tester.element(find.text('Open'));
      await precacheImage(const AssetImage('assets/images/logo.png'), context);
      if (!context.mounted) return;
      await precacheImage(
        const AssetImage('assets/images/logo_white.png'),
        context,
      );
    });
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  for (final locale in ['en', 'ar']) {
    for (final size in [
      const Size(320, 568),
      const Size(430, 932),
      const Size(568, 320),
    ]) {
      testWidgets(
        'long campaign, $locale, $size, large text has accessible pinned controls',
        (tester) async {
          final ar = locale == 'ar';
          final description = ar
              ? 'خصم يصل إلى ٣٠٪ على مجموعة مختارة من المنتجات. تطبق شروط وأحكام الحملة. '
              : 'Up to 30% off selected products. Campaign conditions apply. ';
          await show(
            tester,
            size: size,
            locale: locale,
            scale: 2,
            dark: ar,
            banner: BannersModel(
              title: ar
                  ? 'اسم العلامة التجارية الطويل للحملة الترويجية'
                  : 'A longer campaign brand and promotional title',
              description: List.filled(8, description).join(),
              ids: [7],
            ),
          );
          expect(tester.takeException(), isNull);
          final action = find.byType(PopupCampaignAction);
          final bounds = tester.getRect(action);
          expect(bounds.bottom, lessThanOrEqualTo(size.height - 34));
          expect(bounds.top, greaterThan(24));
          expect(
            tester.getSize(find.byType(IconButton)).shortestSide,
            greaterThanOrEqualTo(48),
          );
          expect(
            Directionality.of(tester.element(action)),
            ar ? TextDirection.rtl : TextDirection.ltr,
          );
          await tester.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -500),
          );
          await tester.pumpAndSettle();
          expect(tester.getRect(action), bounds);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('CTA returns true and preserves product route arguments', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byType(PopupCampaignAction));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(destination!.initialParams.ids, [7, 12]);
    expect(destination!.initialParams.page, 1);
    expect(destination!.fromHome, isTrue);
    expect(destination!.title, S.current.products);
    expect(tester.takeException(), isNull);
  });

  testWidgets('close returns false, backdrop and back return null', (
    tester,
  ) async {
    await show(tester);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(result, isFalse);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.byType(HomeBannerPopupDialog), findsNothing);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.byType(HomeBannerPopupDialog), findsNothing);
  });

  testWidgets(
    'empty optional fields have branded fallback and no products action',
    (tester) async {
      await show(tester, banner: BannersModel(), reduceMotion: true);
      expect(find.byType(PopupCampaignArtwork), findsOneWidget);
      expect(find.byType(PopupCampaignOffer), findsNothing);
      expect(find.byType(PopupCampaignAction), findsNothing);
      expect(tester.takeException(), isNull);
      expect(
        ModalRoute.of(
          tester.element(find.byType(HomeBannerPopupDialog)),
        )!.transitionDuration,
        Duration.zero,
      );
    },
  );

  testWidgets('failed API image retains the branded fallback and controls', (
    tester,
  ) async {
    await show(
      tester,
      banner: BannersModel(
        imageUrl: 'https://example.invalid/missing.png',
        title: 'Brand',
        ids: [1],
      ),
    );
    expect(find.byType(PopupCampaignAction), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'assets/images/logo.png',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('offer wording and qualifiers remain verbatim', (tester) async {
    const description = 'Up to 30% off selected products';
    await show(
      tester,
      banner: BannersModel(title: 'Brand', description: description),
    );
    expect(find.text(description, findRichText: true), findsOneWidget);
    expect(find.text('30% OFF'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('campaign visual preview $locale', (tester) async {
      await show(
        tester,
        locale: locale,
        banner: locale == 'ar'
            ? BannersModel(title: 'باركفيل', description: 'خصم ٣٠٪', ids: [7])
            : null,
      );
      if (const bool.fromEnvironment('POPUP_PREVIEW')) {
        final boundary =
            capture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '/tmp/bond-popup-preview-$locale.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      expect(tester.takeException(), isNull);
    });
  }
}
