import 'package:bond/core/bloc/global_cubit/global_cubit.dart';
import 'package:bond/core/services/language/language_sync.dart';
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/config/environment/environment_helper.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/config/theme/app_theme.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/global_models/paginated_response.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/models/response/quote_hint_model.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/widgets/cart/quote/promotion_hints.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/models/response/product_promotion_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/widgets/common/product_catalog_price.dart';
import 'package:bond/features/product/presentation/widgets/product/product_item_widget.dart';
import 'package:bond/features/promotions/presentation/cubit/discovery_details_cubit.dart';
import 'package:bond/features/promotions/data/models/response/promotion_model.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/features/promotions/presentation/cubit/discovery_list_cubit.dart';
import 'package:bond/features/promotions/presentation/pages/all_offers_screen.dart';
import 'package:bond/features/promotions/presentation/pages/all_bundles_screen.dart';
import 'package:bond/features/promotions/presentation/pages/promotion_details_screen.dart';
import 'package:bond/features/promotions/presentation/pages/bundle_details_screen.dart';
import 'package:bond/features/promotions/presentation/promotion_navigation.dart';
import 'package:bond/features/promotions/presentation/widgets/bundle_purchase_controls.dart';
import 'package:bond/features/promotions/presentation/widgets/discovery_widgets.dart';
import 'package:bond/features/promotions/presentation/widgets/home_offers_entries.dart';
import 'package:bond/features/settings/data/models/app_settings.dart';
import 'package:bond/generated/l10n.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../orders/quote_cubit_test.dart'
    show QuoteTestRepository, QuoteTestRemote;
import 'discovery_cubit_test.dart'
    show DiscoveryRepository, offer, bundleFixture;

class UnusedProducts implements ProductRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DiscoveryRepository repository;
  late CartCubit cart;
  late SharedPreferences prefs;
  late GlobalCubit global;
  RootStackRouter? router;
  final captureKey = GlobalKey();
  const capture = bool.fromEnvironment('DISCOVERY_SCREENSHOTS');
  setUpAll(() async {
    if (capture) {
      final loader = FontLoader('SomarSans')
        ..addFont(
          rootBundle.load('assets/fonts/somar_sans/SomarSans-Regular.ttf'),
        )
        ..addFont(
          rootBundle.load('assets/fonts/somar_sans/SomarSans-Bold.ttf'),
        );
      await loader.load();
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    }
  });
  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!capture) return;
    await tester.pump();
    final boundary =
        captureKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(
        '/tmp/bond-phase8-$name.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    global = GlobalCubit(prefs, LanguageSync.idle(prefs));
    ApiConfig.isGuest = true;
    ApiConfig.userToken = null;
    ApiConfig.language = Language.english;
    repository = DiscoveryRepository();
    cart = CartCubit(
      QuoteTestRepository(
        OrderLocaleDataSourceImpl(sharedPreferences: prefs),
        QuoteTestRemote(),
      ),
      prefs,
    );
    await sl.reset();
    sl.registerSingleton<SharedPreferences>(prefs);
    sl.registerFactory(() => OffersCubit(repository));
    sl.registerFactory(() => BundlesCubit(repository));
    sl.registerFactory(() => PromotionDetailsCubit(repository));
    sl.registerFactory(() => BundleDetailsCubit(repository));
    sl.registerFactory(() => PromotionProductsCubit(repository));
    sl.registerFactory(
      () => WishlistCubit(
        ProductRepositoryImpl(productRemoteDataSource: UnusedProducts()),
      ),
    );
  });
  tearDown(() async {
    await cart.close();
    await global.close();
    await sl.reset();
  });

  void uiTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        router?.dispose();
        router = null;
      }
    });
  }

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String language = 'en',
    bool dark = false,
  }) async {
    tester.view.physicalSize = const Size(360, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SizeConfig.screenWidth = 360;
    SizeConfig.bodyHeight = 794;
    global.locale = Locale(language);
    global.language = language == 'ar' ? Language.arabic : Language.english;
    router = RootStackRouter.build(
      routes: [
        NamedRouteDef(
          name: 'Harness',
          path: '/',
          initial: true,
          builder: (context, data) => Scaffold(body: child),
        ),
        AutoRoute(
          page: AllOffersRoute.page,
          guards: [PromotionsPreviewGuard()],
        ),
        AutoRoute(
          page: AllBundlesRoute.page,
          guards: [PromotionsPreviewGuard()],
        ),
        AutoRoute(
          page: PromotionDetailsRoute.page,
          guards: [PromotionsPreviewGuard()],
        ),
        AutoRoute(
          page: BundleDetailsRoute.page,
          guards: [PromotionsPreviewGuard()],
        ),
      ],
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 850),
        builder: (context, _) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cart),
            BlocProvider.value(value: global),
          ],
          child: RepaintBoundary(
            key: captureKey,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              locale: Locale(language),
              supportedLocales: S.delegate.supportedLocales,
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              theme: ThemeManger.appTheme(language: global.language),
              darkTheme: ThemeManger.blackTheme(language: global.language),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              routerConfig: router!.config(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
    }
    await tester.pump(const Duration(milliseconds: 400));
  }

  if (!Environment.quotePreviewEnabled) {
    for (final page in [
      const AllOffersScreen(),
      const AllBundlesScreen(),
      const PromotionDetailsScreen(promotionId: 1),
      const BundleDetailsScreen(bundleId: 8),
    ]) {
      uiTest(
        '${page.runtimeType} is blocked before API access outside preview',
        (tester) async {
          await pump(tester, page);
          expect(find.text(S.current.discoveryPreviewOnly), findsOneWidget);
          expect(repository.offerCalls, isEmpty);
          expect(repository.bundleCalls, isEmpty);
          expect(repository.promotionCalls, isEmpty);
          expect(repository.bundleDetailCalls, isEmpty);
        },
      );
    }
    uiTest(
      'home entries, badge/hint destinations and direct routes remain gated',
      (tester) async {
        await pump(tester, const HomeOffersEntries());
        expect(find.text(S.current.offersTitle), findsNothing);
        expect(promotionDestination(id: 4, type: 'direct_discount'), isNull);
        expect(hintDestination(id: 4, type: 'add_get_items'), isNull);
        router!.push(PromotionDetailsRoute(promotionId: 4));
        await drain(tester);
        expect(router!.current.name, 'Harness');
        expect(repository.promotionCalls, isEmpty);
      },
    );
    return;
  }

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      uiTest(
        'offers and bundles long text, missing images, $language dark=$dark',
        (tester) async {
          repository.offers = (_) async => Right(
            PaginatedResponse(
              data: [offer()..title = List.filled(10, 'عرض Offer').join(' ')],
              pageNumber: 0,
              totalPages: 1,
            ),
          );
          await pump(
            tester,
            const AllOffersScreen(),
            language: language,
            dark: dark,
          );
          expect(
            find.text(List.filled(10, 'عرض Offer').join(' ')),
            findsOneWidget,
          );
          expect(repository.offerCalls, hasLength(1));
          expect(tester.takeException(), isNull);
          if (language == 'en' && !dark) await screenshot(tester, 'offers');
          router!.push(const AllBundlesRoute());
          await drain(tester);
          expect(find.textContaining('75.25 ${S.current.egp}'), findsOneWidget);
          expect(find.textContaining('100 ${S.current.egp}'), findsOneWidget);
          expect(find.textContaining('24.75'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  uiTest('offers loading, type filter and retry do not repeat on rebuild', (
    tester,
  ) async {
    final pending =
        Completer<Either<Failure, PaginatedResponse<PromotionModel>>>();
    repository.offers = (_) => pending.future;
    await pump(tester, const AllOffersScreen());
    expect(find.byType(DiscoverySkeleton), findsOneWidget);
    pending.complete(
      const Left(ServerFailure(error: 'Raw server exception', code: 400)),
    );
    await drain(tester);
    expect(find.text(S.current.offerListFailure), findsOneWidget);
    expect(find.text('Raw server exception'), findsNothing);
    repository.offers = (_) async =>
        Right(PaginatedResponse(data: [offer()], pageNumber: 0, totalPages: 1));
    await tester.tap(find.text(S.current.discoveryTryAgain));
    await drain(tester);
    await tester.tap(find.text(S.current.offerDirectDiscount));
    await drain(tester);
    expect(
      find.text(S.current.offerFilteredTitle(S.current.offerDirectDiscount)),
      findsOneWidget,
    );
    await tester.tap(find.text(S.current.offerClearFilter).first);
    await drain(tester);
    expect(find.text('Backend offer عرض خاص'), findsOneWidget);
    expect(repository.offerCalls.last.type, isNull);
    final count = repository.offerCalls.length;
    await tester.pump();
    expect(repository.offerCalls, hasLength(count));
  });
  uiTest(
    'empty bundles and pagination ambiguity show local explanatory states',
    (tester) async {
      repository.bundles = (_) async => const Right(
        PaginatedResponse(data: [], pageNumber: 0, totalPages: 1),
      );
      await pump(tester, const AllBundlesScreen());
      expect(find.text(S.current.bundleNoneTitle), findsOneWidget);
      router!.push(const AllOffersRoute());
      repository.offers = (_) async => Right(
        PaginatedResponse(data: [offer()], pageNumber: 0, totalPages: 3),
      );
      await drain(tester);
      await tester.scrollUntilVisible(
        find.text(S.current.discoveryPaginationPending),
        300,
        scrollable: find
            .descendant(
              of: find.byType(AllOffersScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(repository.offerCalls, hasLength(1));
    },
  );
  uiTest('sorting bundles keeps cart actions separate from details', (
    tester,
  ) async {
    final discoveryBundles = [
      bundleFixture(id: 8)..title = 'Skincare kit',
      bundleFixture(id: 9)
        ..title = 'Travel kit'
        ..price = 45
        ..savingsPercentage = 10
        ..startsAt = DateTime(2026, 11, 1),
    ];
    repository.bundles = (_) async => Right(
      PaginatedResponse<BundleModel>(
        data: discoveryBundles,
        pageNumber: 0,
        totalPages: 1,
      ),
    );
    await pump(tester, const AllBundlesScreen());
    expect(
      tester.getTopLeft(find.text('Skincare kit')).dy,
      lessThan(tester.getTopLeft(find.text('Travel kit')).dy),
    );

    await tester.tap(find.byTooltip(S.current.bundleSortLabel));
    await drain(tester);
    await tester.tap(find.text(S.current.bundleSortPrice));
    await drain(tester);
    expect(
      tester.getTopLeft(find.text('Travel kit')).dy,
      lessThan(tester.getTopLeft(find.text('Skincare kit')).dy),
    );

    await tester.tap(find.text(S.current.bundleAddToCart).first);
    await drain(tester);
    expect(cart.bundleCartList.single.promotionId, 9);
    expect(repository.bundleDetailCalls, isEmpty);

    await tester.tap(find.text('Travel kit'));
    await drain(tester);
    expect(repository.bundleDetailCalls, [9]);
    expect(find.text(S.current.bundleComponents), findsOneWidget);
  });

  for (final missing in [true, false]) {
    uiTest(
      'expired or missing promotion handles ${missing ? '404' : 'null data'} gracefully',
      (tester) async {
        repository.promotion = (_) async => missing
            ? const Left(ServerFailure(error: 'Raw model exception', code: 404))
            : const Right(null);
        await pump(tester, const PromotionDetailsScreen(promotionId: 999));
        expect(find.text(S.current.discoveryUnavailable), findsOneWidget);
        expect(find.text('Raw model exception'), findsNothing);
      },
    );
  }
  for (final bundle in [false, true]) {
    for (final (label, note) in [
      ('missing', null),
      ('empty', ''),
      ('blank', ' \n '),
      ('multiline', '  سطر أول\nسطر تاني  '),
    ]) {
      final hasNote = note?.trim().isNotEmpty == true;
      uiTest('${bundle ? 'Bundle' : 'Offer'} details with a $label note', (
        tester,
      ) async {
        repository.promotion = (_) async => Right(offer()..note = note);
        repository.bundle = (_) async => Right(bundleFixture()..note = note);
        await pump(
          tester,
          bundle
              ? const BundleDetailsScreen(bundleId: 8)
              : const PromotionDetailsScreen(promotionId: 1),
          language: bundle ? 'ar' : 'en',
          dark: bundle,
        );
        await drain(tester);
        expect(
          find.byType(DiscoveryNote),
          hasNote ? findsOneWidget : findsNothing,
        );
        if (hasNote) expect(find.text(note!.trim()), findsOneWidget);
        expect(find.text(S.current.offerConditions), findsNothing);
      });
    }
  }
  uiTest(
    'promotion details respects same-as-buy and renders existing product cards',
    (tester) async {
      repository.promotion = (_) async => Right(offer(same: true));
      repository.products = (_, _) async => Right(
        PaginatedResponse(
          data: [
            ProductModel(
              id: 1,
              title: 'Existing product',
              salePrice: 100,
              promoPrice: 75,
              images: [],
              currentStock: '10',
            ),
          ],
          pageNumber: 0,
          totalPages: 1,
        ),
      );
      await pump(
        tester,
        const PromotionDetailsScreen(promotionId: 1, initialRole: 'get'),
      );
      await drain(tester);
      expect(repository.productCalls.single.$2.role, 'buy');
      expect(find.text(S.current.offerRewardProducts), findsNothing);
      await tester.scrollUntilVisible(find.byType(ProductItemWidget), 300);
      expect(find.byType(ProductCatalogPrice), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  uiTest(
    'guest bundle controls preserve component separation, quantity and local persistence',
    (tester) async {
      repository.bundle = (_) async => Right(bundleFixture(availability: 2));
      await pump(
        tester,
        const BundleDetailsScreen(bundleId: 8),
        language: 'ar',
        dark: true,
      );
      await drain(tester);
      await screenshot(tester, 'bundle-details');
      expect(find.text('Product A'), findsOneWidget);
      expect(find.text('Product B'), findsOneWidget);
      final add = find.text(S.current.bundleAddToCart);
      await tester.scrollUntilVisible(add, 300);
      await tester.tap(add);
      await drain(tester);
      expect(cart.bundleCartList.single.promotionId, 8);
      expect(cart.cartList, isEmpty);
      expect(
        prefs.getStringList(OrderLocaleDataSourceImpl.bundleCartKey),
        hasLength(1),
      );
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton &&
              widget.tooltip == S.current.bundleIncrease,
        ),
      );
      await drain(tester);
      expect(cart.bundleCartList.single.quantity, 2);
      expect(cart.state.data!.badgeCount, 2);
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is IconButton &&
                    widget.tooltip == S.current.bundleIncrease,
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is IconButton &&
              widget.tooltip == S.current.bundleDecrease,
        ),
      );
      await drain(tester);
      expect(cart.bundleCartList.single.quantity, 1);
      final restored = CartCubit(cart.orderRepository, prefs);
      await tester.runAsync(() => restored.restoreBundles());
      expect(restored.bundleCartList.single.quantity, 1);
      await tester.runAsync(restored.close);
    },
  );
  uiTest('zero availability disables Add Bundle and increase', (tester) async {
    await pump(
      tester,
      SingleChildScrollView(
        child: BundlePurchaseControls(bundle: bundleFixture(availability: 0)),
      ),
    );
    await drain(tester);
    expect(
      tester.widget<CustomButton>(find.byType(CustomButton)).isActive,
      isFalse,
    );
    expect(
      tester
          .widget<IconButton>(
            find.byWidgetPredicate(
              (widget) =>
                  widget is IconButton &&
                  widget.tooltip == S.current.bundleIncrease,
            ),
          )
          .onPressed,
      isNull,
    );
    expect(cart.bundleCartList, isEmpty);
  });
  for (final type in ['direct_discount', 'bundle']) {
    uiTest(
      'product $type badge navigates independently of product/cart actions',
      (tester) async {
        var outerTaps = 0;
        final product = ProductModel(
          id: 1,
          title: 'Product',
          salePrice: 100,
          images: [],
          promotions: [
            ProductPromotionModel(id: 11, type: type, label: 'Tap this offer'),
          ],
        );
        await pump(
          tester,
          GestureDetector(
            onTap: () => outerTaps++,
            child: ProductPromotionLabels(product: product),
          ),
        );
        await tester.tap(find.text('Tap this offer'));
        await drain(tester);
        expect(outerTaps, 0);
        expect(cart.isEmpty, isTrue);
        if (type == 'bundle') {
          expect(repository.bundleDetailCalls, [11]);
          expect(repository.promotionCalls, isEmpty);
        } else {
          expect(repository.promotionCalls, [11]);
          expect(repository.bundleDetailCalls, isEmpty);
        }
      },
    );
  }
  uiTest(
    'existing product card badge cannot trigger product, wishlist or cart actions',
    (tester) async {
      var wishlistTaps = 0;
      final product = ProductModel(
        id: 1,
        title: 'Product',
        salePrice: 100,
        images: [],
        currentStock: '10',
        promotions: [
          ProductPromotionModel(
            id: 11,
            type: 'direct_discount',
            label: 'Independent badge',
          ),
        ],
      );
      await pump(
        tester,
        Center(
          child: SizedBox(
            width: 180,
            height: 360,
            child: ProductItemWidget(
              product: product,
              index: 0,
              isLiked: false,
              onFavTapped: (_) => wishlistTaps++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Independent badge'));
      await drain(tester);
      expect(repository.promotionCalls, [11]);
      expect(wishlistTaps, 0);
      expect(cart.isEmpty, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  for (final type in [
    'add_buy_items',
    'add_get_items',
    'spend_more',
    'limit_reached',
  ]) {
    uiTest('hint $type uses backend role and never changes cart', (
      tester,
    ) async {
      repository.promotion = (_) async => Right(
        offer(
          type: type == 'spend_more' ? 'spend_x_get_y' : 'buy_x_get_y',
          same: false,
        ),
      );
      await pump(
        tester,
        PromotionHints(
          hints: [
            QuoteHintModel(promotionId: 4, type: type, count: 1, amount: 50),
          ],
        ),
      );
      final label = switch (type) {
        'add_buy_items' => S.current.quoteHintBuy,
        'add_get_items' => S.current.quoteHintReward,
        'spend_more' => S.current.quoteHintSpend,
        _ => S.current.quoteHintLimit,
      };
      await tester.tap(find.textContaining(label));
      await drain(tester);
      expect(cart.isEmpty, isTrue);
      if (type == 'limit_reached') {
        expect(repository.promotionCalls, isEmpty);
      } else {
        expect(repository.promotionCalls, [4]);
        expect(
          repository.productCalls.single.$2.role,
          type == 'add_buy_items'
              ? 'buy'
              : type == 'add_get_items'
              ? 'get'
              : null,
        );
      }
    });
  }
  uiTest('Home entry points load no APIs until selected', (tester) async {
    await pump(tester, const HomeOffersEntries());
    expect(repository.offerCalls, isEmpty);
    expect(repository.bundleCalls, isEmpty);
    await tester.tap(find.text(S.current.offersTitle));
    await drain(tester);
    expect(repository.offerCalls, hasLength(1));
  });

  uiTest('Home artwork fills each card and falls back without resizing', (
    tester,
  ) async {
    final settings = ValueNotifier(AppSettings());
    addTearDown(settings.dispose);

    Completer<ImageInfo> pendingImage(String url) {
      final provider = CachedNetworkImageProvider(url);
      final pending = Completer<ImageInfo>();
      final cache = PaintingBinding.instance.imageCache;
      cache.putIfAbsent(
        provider,
        () => OneFrameImageStreamCompleter(pending.future),
      );
      addTearDown(() => cache.evict(provider));
      return pending;
    }

    ImageInfo artwork() {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawPaint(Paint()..color = Colors.teal);
      final picture = recorder.endRecording();
      final image = picture.toImageSync(320, 100);
      picture.dispose();
      return ImageInfo(image: image);
    }

    await pump(
      tester,
      SingleChildScrollView(
        child: ValueListenableBuilder<AppSettings>(
          valueListenable: settings,
          builder: (_, settings, _) => HomeOffersEntries(
            offerIcon: settings.offerIcon,
            bundleIcon: settings.bundleIcon,
          ),
        ),
      ),
    );

    final entries = find.byType(HomeOffersEntries);
    final cards = find.descendant(of: entries, matching: find.byType(Card));
    final offerCard = cards.at(0);
    final bundleCard = cards.at(1);
    final offerTapTarget = find.descendant(
      of: offerCard,
      matching: find.byType(InkWell),
    );
    final bundleTapTarget = find.descendant(
      of: bundleCard,
      matching: find.byType(InkWell),
    );
    final offerBounds = tester.getRect(offerTapTarget);
    final bundleBounds = tester.getRect(bundleTapTarget);
    final offerTitle = find.text(S.current.offersTitle).hitTestable();
    final bundleTitle = find.text(S.current.bundlesTitle).hitTestable();
    final offerIcon = find.byIcon(Icons.local_offer_outlined).hitTestable();
    final bundleIcon = find.byIcon(Icons.inventory_2_outlined).hitTestable();
    expect(offerTitle, findsOneWidget);
    expect(bundleTitle, findsOneWidget);
    expect(offerIcon, findsOneWidget);
    expect(bundleIcon, findsOneWidget);

    const offerUrl = 'https://example.invalid/home-offers.png';
    const bundleUrl = 'https://example.invalid/home-bundles.png';
    final offerImage = pendingImage(offerUrl);
    final bundleImage = pendingImage(bundleUrl);
    settings.value = AppSettings.fromJson({
      'offer_icon': ' $offerUrl ',
      'bundle_icon': bundleUrl,
    });
    await tester.pump();
    expect(offerTitle, findsOneWidget);
    expect(bundleTitle, findsOneWidget);

    offerImage.complete(artwork());
    bundleImage.completeError(StateError('Image unavailable'));
    await tester.pumpAndSettle();
    final renderedOffer = find.descendant(
      of: offerCard,
      matching: find.byType(RawImage),
    );
    expect(tester.widget<RawImage>(renderedOffer).fit, BoxFit.cover);
    expect(tester.widget<RawImage>(renderedOffer).color, isNull);
    expect(tester.getRect(renderedOffer), offerBounds);
    expect(tester.getRect(bundleTapTarget), bundleBounds);
    final card = tester.widget<Card>(offerCard);
    expect(card.clipBehavior, Clip.antiAlias);
    expect(
      (card.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(16),
    );
    expect(offerTitle, findsNothing);
    expect(offerIcon, findsNothing);
    expect(bundleTitle, findsOneWidget);
    expect(bundleIcon, findsOneWidget);
    expect(repository.offerCalls, isEmpty);
    expect(repository.bundleCalls, isEmpty);

    await tester.tapAt(offerBounds.topLeft + const Offset(16, 8));
    await drain(tester);
    expect(router!.current.name, AllOffersRoute.name);
    router!.pop();
    await drain(tester);

    const updatedBundleUrl = 'https://example.invalid/home-bundles-v2.png';
    pendingImage(updatedBundleUrl).complete(artwork());
    settings.value = AppSettings(
      offerIcon: '/relative/path.png',
      bundleIcon: updatedBundleUrl,
    );
    await tester.pumpAndSettle();
    final renderedBundle = find.descendant(
      of: bundleCard,
      matching: find.byType(RawImage),
    );
    expect(tester.widget<RawImage>(renderedBundle).fit, BoxFit.cover);
    expect(tester.getRect(renderedBundle), bundleBounds);
    expect(tester.getRect(offerTapTarget), offerBounds);
    expect(offerTitle, findsOneWidget);
    expect(offerIcon, findsOneWidget);
    expect(bundleTitle, findsNothing);
    expect(bundleIcon, findsNothing);

    await tester.tapAt(bundleBounds.topLeft + const Offset(16, 8));
    await drain(tester);
    expect(router!.current.name, AllBundlesRoute.name);
    router!.pop();
    await drain(tester);

    settings.value = AppSettings(offerIcon: '', bundleIcon: '  ');
    await tester.pumpAndSettle();
    expect(offerTitle, findsOneWidget);
    expect(bundleTitle, findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });
}
