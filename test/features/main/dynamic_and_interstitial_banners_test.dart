import 'dart:async';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/presentation/widget/home/banner/banner_presentation_coordinator.dart';
import 'package:bond/features/main/presentation/widget/home/banner/dynamic_banner_slot.dart';
import 'package:bond/features/main/presentation/widget/home/banner/interstitial_banner_dialog.dart';
import 'package:bond/generated/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

String _seedCachedImage(
  WidgetTester tester,
  String url, {
  int width = 800,
  int height = 300,
  Color color = Colors.teal,
}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final provider = CachedNetworkImageProvider(url);
  final cache = PaintingBinding.instance.imageCache;
  cache.evict(provider);
  cache.putIfAbsent(
    provider,
    () => OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: picture.toImageSync(width, height))),
    ),
  );
  picture.dispose();
  addTearDown(() => cache.evict(provider));
  return url;
}

Completer<ImageInfo> _seedFailingImage(String url) {
  final provider = CachedNetworkImageProvider(url);
  final completer = Completer<ImageInfo>();
  final cache = PaintingBinding.instance.imageCache;
  cache.evict(provider);
  cache.putIfAbsent(
    provider,
    () => OneFrameImageStreamCompleter(completer.future),
  );
  addTearDown(() => cache.evict(provider));
  return completer;
}

void main() {
  group('Dynamic inline banners (BannerSlot / SliverBannerSlot)', () {
    testWidgets(
      'stacks multiple banners vertically in display_order, hides empty slots, and navigates on tap',
      (tester) async {
        final url1 = _seedCachedImage(
          tester,
          'https://example.invalid/banner1.png',
          width: 800,
          height: 300,
        );
        final url2 = _seedCachedImage(
          tester,
          'https://example.invalid/banner2.png',
          width: 800,
          height: 400,
        );

        num? openedProductId;
        final router = RootStackRouter.build(
          routes: [
            NamedRouteDef(
              name: 'Harness',
              path: '/',
              initial: true,
              builder: (_, _) {
                final banners = [
                  BannersModel.fromJson({
                    'id': 1,
                    'type': 'banner',
                    'position': '  After  Slider ',
                    'display_order': '10',
                    'image': url1,
                    'redirect_type': 'product',
                    'redirect_id': 99,
                  }),
                  BannersModel.fromJson({
                    'id': 2,
                    'type': 'banner',
                    'position': 'after_slider',
                    'display_order': '2',
                    'image': url2,
                    'redirect_type': 'product',
                    'redirect_id': 55,
                  }),
                ];
                return Scaffold(
                  body: CustomScrollView(
                    slivers: [
                      SliverBannerSlot(
                        position: BannerPosition.homeTop,
                        banners: banners,
                      ),
                      SliverBannerSlot(
                        position: BannerPosition.afterSlider,
                        banners: banners,
                      ),
                    ],
                  ),
                );
              },
            ),
            NamedRouteDef(
              name: ProductDetailsRoute.name,
              path: '/product',
              builder: (_, data) {
                openedProductId =
                    data.argsAs<ProductDetailsRouteArgs>().product.id;
                return const Scaffold(body: Text('ProductDestination'));
              },
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: router.config(),
            locale: const Locale('en'),
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Empty slot hides completely with zero height.
        expect(find.byKey(const ValueKey('banner_slot_home_top')), findsNothing);

        // Two banners in after_slider stack vertically in numeric order (id 2 before id 1).
        final firstCard = find.byKey(
          const ValueKey('dynamic_banner_banner:id:2'),
        );
        final secondCard = find.byKey(
          const ValueKey('dynamic_banner_banner:id:1'),
        );
        expect(firstCard, findsOneWidget);
        expect(secondCard, findsOneWidget);

        final firstRect = tester.getRect(firstCard);
        final secondRect = tester.getRect(secondCard);
        expect(firstRect.top, lessThan(secondRect.top));
        expect(secondRect.top - firstRect.bottom, closeTo(12, 0.5));
        // Preserves natural aspect ratio (800x400 -> 2:1, 800x300 -> 8:3).
        expect(firstRect.width / firstRect.height, closeTo(2.0, 0.05));
        expect(secondRect.width / secondRect.height, closeTo(8 / 3, 0.05));

        // Tapping the first card navigates via centralized redirect handler.
        await tester.tap(firstCard);
        await tester.pumpAndSettle();
        expect(openedProductId, 55);
        expect(find.text('ProductDestination'), findsOneWidget);
      },
    );

    testWidgets('collapses gracefully when an inline banner image fails to load', (
      tester,
    ) async {
      const url = 'https://example.invalid/broken-banner.png';
      final pending = _seedFailingImage(url);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BannerSlot(
              position: BannerPosition.productsTop,
              banners: [
                BannersModel(
                  id: 10,
                  type: 'banner',
                  position: 'products_top',
                  image: url,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      pending.completeError(StateError('404'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('banner_slot_products_top')),
        findsNothing,
      );
    });

    testWidgets(
      'recovers when a failed dynamic banner is refreshed with a valid image URL',
      (tester) async {
        const brokenUrl = 'https://example.invalid/broken-refresh.png';
        final pending = _seedFailingImage(brokenUrl);
        final fixedUrl = _seedCachedImage(
          tester,
          'https://example.invalid/fixed-refresh.png',
          width: 800,
          height: 300,
        );

        final bannersNotifier = ValueNotifier<List<BannersModel>>([
          BannersModel(
            id: 42,
            type: 'banner',
            position: 'offers_top',
            image: brokenUrl,
          ),
        ]);
        addTearDown(bannersNotifier.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ValueListenableBuilder<List<BannersModel>>(
                valueListenable: bannersNotifier,
                builder: (_, banners, _) => BannerSlot(
                  position: BannerPosition.offersTop,
                  banners: banners,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        pending.completeError(StateError('404'));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('banner_slot_offers_top')),
          findsNothing,
        );

        bannersNotifier.value = [
          BannersModel(
            id: 42,
            type: 'banner',
            position: 'offers_top',
            image: fixedUrl,
          ),
        ];
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('banner_slot_offers_top')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('dynamic_banner_banner:id:42')),
          findsOneWidget,
        );
      },
    );
  });

  group('InterstitialBannerDialog UI, orientation, RTL, back, and tap safety', () {
    for (final locale in ['en', 'ar']) {
      for (final aspect in [
        (name: 'portrait', width: 600, height: 1000, size: const Size(390, 844)),
        (name: 'landscape', width: 1200, height: 600, size: const Size(390, 844)),
      ]) {
        testWidgets(
          'renders ${aspect.name} interstitial without distortion in $locale with accessible SafeArea close',
          (tester) async {
            tester.view.physicalSize = aspect.size;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            final url = _seedCachedImage(
              tester,
              'https://example.invalid/interstitial_${aspect.name}_$locale.png',
              width: aspect.width,
              height: aspect.height,
            );

            bool? dialogResult;
            await tester.pumpWidget(
              MaterialApp(
                locale: Locale(locale),
                supportedLocales: S.delegate.supportedLocales,
                localizationsDelegates: const [
                  S.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    padding: const EdgeInsets.only(top: 24, bottom: 34),
                  ),
                  child: child!,
                ),
                home: Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () async {
                        dialogResult = await InterstitialBannerDialog.show(
                          context: context,
                          banner: BannersModel(
                            id: 1,
                            type: 'interstitial',
                            image: url,
                            title: 'Big Promo',
                          ),
                        );
                      },
                      child: const Text('Show'),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            await tester.tap(find.text('Show'));
            await tester.pumpAndSettle();

            final closeFinder = find.byKey(
              const ValueKey('interstitial_close_button'),
            );
            expect(closeFinder, findsOneWidget);
            final closeRect = tester.getRect(closeFinder);
            expect(closeRect.top, greaterThanOrEqualTo(24));
            expect(closeRect.shortestSide, greaterThanOrEqualTo(48));

            final imageRect = tester.getRect(find.byType(RawImage));
            final expectedRatio = aspect.width / aspect.height;
            expect(
              imageRect.width / imageRect.height,
              closeTo(expectedRatio, 0.05),
            );

            // Close button dismisses immediately (no countdown).
            await tester.tap(closeFinder);
            await tester.pumpAndSettle();
            expect(dialogResult, isFalse);
            expect(find.byType(InterstitialBannerDialog), findsNothing);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets(
      'dismisses safely before redirect on tap, guards rapid taps, and supports system back',
      (tester) async {
        final url = _seedCachedImage(
          tester,
          'https://example.invalid/interstitial_tap.png',
          width: 800,
          height: 800,
        );
        final events = <String>[];
        num? openedProductId;

        final realRouter = RootStackRouter.build(
          routes: [
            NamedRouteDef(
              name: 'Harness',
              path: '/',
              initial: true,
              builder: (context, _) => Scaffold(
                body: Column(
                  children: [
                    TextButton(
                      onPressed: () async {
                        final res = await InterstitialBannerDialog.show(
                          context: context,
                          banner: BannersModel(
                            id: 7,
                            type: 'interstitial',
                            image: url,
                            redirectType: 'product',
                            redirectId: 321,
                          ),
                        );
                        events.add('closed:$res');
                      },
                      child: const Text('OpenValid'),
                    ),
                    TextButton(
                      onPressed: () async {
                        final res = await InterstitialBannerDialog.show(
                          context: context,
                          banner: BannersModel(
                            id: 8,
                            type: 'interstitial',
                            image: url,
                            redirectType: 'product',
                            redirectId: 0,
                          ),
                        );
                        events.add('invalidClosed:$res');
                      },
                      child: const Text('OpenInvalid'),
                    ),
                  ],
                ),
              ),
            ),
            NamedRouteDef(
              name: ProductDetailsRoute.name,
              path: '/product',
              builder: (_, data) {
                openedProductId =
                    data.argsAs<ProductDetailsRouteArgs>().product.id;
                events.add('pushed:$openedProductId');
                return const Scaffold(body: Text('ProductDest'));
              },
            ),
          ],
        );
        addTearDown(realRouter.dispose);

        await tester.pumpWidget(
          MaterialApp.router(
            routerConfig: realRouter.config(),
            locale: const Locale('en'),
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        );
        await tester.pumpAndSettle();

        // 1. Invalid redirect does not navigate on tap; system back dismisses cleanly.
        await tester.tap(find.text('OpenInvalid'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(RawImage));
        await tester.pumpAndSettle();
        expect(find.byType(InterstitialBannerDialog), findsOneWidget);
        expect(find.text('ProductDest'), findsNothing);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(InterstitialBannerDialog), findsNothing);

        // 2. Valid redirect dismisses before navigating, and rapid double tap navigates once.
        await tester.tap(find.text('OpenValid'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(RawImage));
        await tester.tap(find.byType(RawImage), warnIfMissed: false);
        await tester.pumpAndSettle();

        expect(find.byType(InterstitialBannerDialog), findsNothing);
        expect(find.text('ProductDest'), findsOneWidget);
        expect(openedProductId, 321);
        expect(events.where((e) => e == 'pushed:321').length, 1);
      },
    );

    testWidgets(
      'dismissing an interstitial with a valid redirect via close, backdrop, or back never navigates',
      (tester) async {
        final url = _seedCachedImage(
          tester,
          'https://example.invalid/interstitial_dismiss_only.png',
          width: 600,
          height: 600,
        );
        var navigationCount = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => InterstitialBannerDialog.show(
                    context: context,
                    banner: BannersModel(
                      id: 11,
                      type: 'interstitial',
                      image: url,
                      redirectType: 'product',
                      redirectId: 500,
                    ),
                    onNavigate: (_, _) async {
                      navigationCount++;
                      return true;
                    },
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Close button.
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('interstitial_close_button')));
        await tester.pumpAndSettle();
        expect(find.byType(InterstitialBannerDialog), findsNothing);

        // 2. Backdrop tap outside artwork.
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(4, 4));
        await tester.pumpAndSettle();
        expect(find.byType(InterstitialBannerDialog), findsNothing);

        // 3. System back.
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(InterstitialBannerDialog), findsNothing);

        expect(navigationCount, 0);
      },
    );
  });

  group('BannerPresentationCoordinator conflict, session cap, and lifecycle', () {
    testWidgets(
      'gives popup priority, does not immediately show interstitial after popup dismissal, and defers to next eligible Home entry',
      (tester) async {
        final shown = <String>[];
        final coordinator = BannerPresentationCoordinator(
          popupPresenter: (_, banner) async {
            shown.add('popup:${banner.id}');
            return false;
          },
          interstitialPresenter: (_, banner) async {
            shown.add('interstitial:${banner.id}');
            return false;
          },
          imagePreloader: (_, _) async => true,
        );

        late BuildContext capturedContext;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                capturedContext = context;
                return const Scaffold(body: SizedBox.shrink());
              },
            ),
          ),
        );

        final banners = [
          BannersModel(
            id: 1,
            type: 'popup',
            displayOrder: 1,
            title: 'Popup 1',
          ),
          BannersModel(
            id: 2,
            type: 'interstitial',
            displayOrder: 2,
            image: 'https://cdn.example.com/i2.png',
          ),
          BannersModel(
            id: 3,
            type: 'interstitial',
            displayOrder: 1,
            image: 'https://cdn.example.com/i3.png',
          ),
        ];

        // First Home entry: popup wins; interstitial must NOT show right after popup.
        await coordinator.handleHomeBanners(
          context: capturedContext,
          banners: banners,
          allowInterstitial: true,
        );
        expect(shown, ['popup:1']);
        expect(coordinator.hasShownInterstitialThisSession, isFalse);

        // Refresh / rebuild / tab switch / app resume on the same Home entry (allowInterstitial: false).
        await coordinator.handleHomeBanners(
          context: capturedContext,
          banners: banners,
          allowInterstitial: false,
        );
        expect(shown, ['popup:1']);
        expect(coordinator.hasShownInterstitialThisSession, isFalse);

        // Later eligible Home entry: popup already shown, so first interstitial by display_order (id: 3) shows once.
        await coordinator.handleHomeBanners(
          context: capturedContext,
          banners: banners,
          allowInterstitial: true,
        );
        expect(shown, ['popup:1', 'interstitial:3']);
        expect(coordinator.hasShownInterstitialThisSession, isTrue);

        // Even another Home entry in the same session must never show another interstitial.
        await coordinator.handleHomeBanners(
          context: capturedContext,
          banners: banners,
          allowInterstitial: true,
        );
        expect(shown, ['popup:1', 'interstitial:3']);
      },
    );

    testWidgets(
      'skips interstitials with failed image preloads and never interrupts non-current routes',
      (tester) async {
        final shown = <String>[];
        final coordinator = BannerPresentationCoordinator(
          popupPresenter: (_, banner) async {
            shown.add('popup:${banner.id}');
            return false;
          },
          interstitialPresenter: (_, banner) async {
            shown.add('interstitial:${banner.id}');
            return false;
          },
          imagePreloader: (_, url) async => !url.contains('broken'),
        );

        late BuildContext homeContext;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                homeContext = context;
                return Scaffold(
                  body: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const Scaffold(body: Text('Checkout')),
                        ),
                      );
                    },
                    child: const Text('GoCheckout'),
                  ),
                );
              },
            ),
          ),
        );

        final banners = [
          BannersModel(
            id: 1,
            type: 'interstitial',
            displayOrder: 1,
            image: 'https://cdn.example.com/broken.png',
          ),
          BannersModel(
            id: 2,
            type: 'interstitial',
            displayOrder: 2,
            image: 'https://cdn.example.com/good.png',
          ),
        ];

        // Navigate to Checkout so Home is NOT current -> must NOT present.
        await tester.tap(find.text('GoCheckout'));
        await tester.pumpAndSettle();

        await coordinator.handleHomeBanners(
          context: homeContext,
          banners: banners,
          allowInterstitial: true,
        );
        expect(shown, isEmpty);
        expect(coordinator.hasShownInterstitialThisSession, isFalse);

        // Return to Home -> skips broken id:1 and presents good id:2.
        Navigator.of(homeContext).pop();
        await tester.pumpAndSettle();

        await coordinator.handleHomeBanners(
          context: homeContext,
          banners: banners,
          allowInterstitial: true,
        );
        expect(shown, ['interstitial:2']);
        expect(coordinator.hasShownInterstitialThisSession, isTrue);
      },
    );
  });
}
