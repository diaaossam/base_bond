import 'dart:async';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/global_cubit/global_cubit.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/main/data/datasources/main_remote_data_source.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';
import 'package:bond/features/main/presentation/cubit/banner/banners_cubit.dart';
import 'package:bond/features/main/presentation/cubit/home_product_sections/home_product_sections_cubit.dart';
import 'package:bond/features/main/presentation/pages/all_brands_screen.dart';
import 'package:bond/features/main/presentation/widget/home/home_brands_section.dart';
import 'package:bond/features/main/presentation/widget/home/home_product_section_widget.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/data/models/response/product_comparison_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/brand/brand_cubit.dart';
import 'package:bond/generated/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubGlobalCubit extends Cubit<BaseState<void>> implements GlobalCubit {
  _StubGlobalCubit(this.locale) : super(BaseState());

  @override
  Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  @override
  Language get language => isArabic ? Language.arabic : Language.english;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBrandProductRemote implements ProductRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  _FakeBrandProductRemote(this.brandsCompleter);

  final Completer<List<BrandModel>> brandsCompleter;
  int getBrandsCalls = 0;

  @override
  Future<List<BrandModel>> getBrands({bool? featured, bool? hasProducts}) {
    getBrandsCalls++;
    return brandsCompleter.future;
  }

  @override
  Future<List<ProductModel>> getProducts(ProductParams params) async =>
      const [];

  @override
  Future<ProductComparison> compareProducts(List<num> ids) =>
      throw UnimplementedError();

  @override
  Future<List<GenericModel>> getActiveSubstances() =>
      throw UnimplementedError();

  @override
  Future<List<CategoryModel>> getCategories() => throw UnimplementedError();

  @override
  Future<ProductModel> getProductDetails(num id) => throw UnimplementedError();

  @override
  Future<List<ProductModel>> getSimilarProducts(num id) =>
      throw UnimplementedError();

  @override
  Future<List<GenericModel>> getSubCategories({required num id}) =>
      throw UnimplementedError();

  @override
  Future<List<GenericModel>> getSubDivision({
    required num id,
    required num categoryId,
  }) => throw UnimplementedError();

  @override
  Future<List<ProductModel>> getWishList() async => const [];

  @override
  Future<Unit> notifyWhenAvailable(num productId) => throw UnimplementedError();

  @override
  Future<String> toggleWishList(num productId) async => 'ok';
}

class _FakeMainRemote implements MainRemoteDataSource {
  _FakeMainRemote(this.banners);

  final List<BannersModel> banners;

  @override
  Future<List<BannersModel>> getAllBanners({
    List<String>? types,
    String? position,
  }) async => banners;

  @override
  Future<List<HomeSectionModel>> getHomeSections() async => const [];

  @override
  Future<HomeSectionItemsPage> getHomeSectionItems({
    required num id,
    required int page,
    int perPage = homeSectionItemsPerPage,
    String? itemType,
  }) => throw UnimplementedError();
}

String _seedImage(String url, {int width = 400, int height = 160}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = Colors.blueGrey,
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

void main() {
  for (final locale in ['en', 'ar']) {
    testWidgets(
      'renders shimmer, then all brands without 6-item cap, opens brand products & AllBrandsScreen, and places after_brands banner in $locale',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final logoUrl = _seedImage(
          'https://example.invalid/brand_logo_$locale.png',
        );
        final afterBrandsBannerUrl = _seedImage(
          'https://example.invalid/after_brands_$locale.png',
          width: 800,
          height: 300,
        );

        final brandsCompleter = Completer<List<BrandModel>>();
        final remote = _FakeBrandProductRemote(brandsCompleter);
        final repo = ProductRepositoryImpl(productRemoteDataSource: remote);
        final brandCubit = BrandCubit(repo)..getBrands();
        addTearDown(brandCubit.close);

        final sectionsCubit = HomeProductSectionsCubit(repo);
        addTearDown(sectionsCubit.close);

        final bannersCubit = BannersCubit(
          MainRepositoryImpl(
            mainRemoteDataSource: _FakeMainRemote([
              BannersModel(
                id: 77,
                type: 'banner',
                position: 'after_brands',
                displayOrder: 1,
                image: afterBrandsBannerUrl,
              ),
            ]),
          ),
        );
        addTearDown(bannersCubit.close);

        AllProductsRouteArgs? openedBrandArgs;
        final router = RootStackRouter.build(
          routes: [
            NamedRouteDef(
              name: 'Harness',
              path: '/',
              initial: true,
              builder: (context, _) {
                SizeConfig().init(context);
                return const Scaffold(
                  body: CustomScrollView(
                    slivers: [
                      HomeBrandsSection(),
                      HomeBrandsBannerSliver(),
                      HomeBottomBannerSliver(),
                    ],
                  ),
                );
              },
            ),
            NamedRouteDef(
              name: AllProductsRoute.name,
              path: '/products',
              builder: (_, data) {
                openedBrandArgs = data.argsAs<AllProductsRouteArgs>();
                return const Scaffold(body: Text('BrandProductsDestination'));
              },
            ),
          ],
        );
        addTearDown(router.dispose);

        final GlobalCubit globalCubit = _StubGlobalCubit(Locale(locale));
        addTearDown(globalCubit.close);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<GlobalCubit>.value(value: globalCubit),
              BlocProvider.value(value: brandCubit),
              BlocProvider.value(value: sectionsCubit),
              BlocProvider.value(value: bannersCubit),
            ],
            child: ScreenUtilInit(
              designSize: const Size(360, 850),
              builder: (_, _) => MaterialApp.router(
                routerConfig: router.config(),
                locale: Locale(locale),
                supportedLocales: S.delegate.supportedLocales,
                localizationsDelegates: const [
                  S.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        // Loading state displays shimmer.
        expect(find.byKey(const ValueKey('home_brands_shimmer')), findsOneWidget);

        // Complete with 10 brands (no arbitrary 6-brand limit) including one with missing logo.
        final brands = List.generate(
          10,
          (i) => BrandModel(
            id: i + 1,
            title: 'Brand ${i + 1}',
            image: i == 1 ? null : logoUrl,
            displayOrder: i + 1,
            status: 'active',
          ),
        );
        brandsCompleter.complete(brands);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byKey(const ValueKey('home_brands_section')), findsOneWidget);
        expect(find.text(S.current.brands), findsOneWidget);
        expect(find.text(S.current.seeMore), findsOneWidget);

        final listFinder = find.byKey(const ValueKey('home_brands_list'));
        expect(tester.getSize(listFinder).height, closeTo(82.0, 0.01));

        final card1 = find.byKey(const ValueKey('brand_card_1'));
        final card1Rect = tester.getRect(card1);
        expect(card1Rect.width, closeTo(125.0, 0.01));
        expect(card1Rect.height, closeTo(70.0, 0.01));

        // The logo uses BoxFit.contain inside ClipRRect(8) with internal padding, and no text label.
        final clipRRectFinder = find.descendant(
          of: card1,
          matching: find.byType(ClipRRect),
        );
        expect(clipRRectFinder, findsOneWidget);
        expect(
          tester.widget<ClipRRect>(clipRRectFinder).borderRadius,
          BorderRadius.circular(8),
        );

        final logo = find.descendant(of: card1, matching: find.byType(Image));
        expect(tester.widget<Image>(logo).fit, BoxFit.contain);
        final logoRect = tester.getRect(logo);
        final innerPaddedRect = Rect.fromLTRB(
          card1Rect.left + 15,
          card1Rect.top + 11,
          card1Rect.right - 15,
          card1Rect.bottom - 11,
        );
        expect(logoRect.left, greaterThanOrEqualTo(innerPaddedRect.left - 0.1));
        expect(
          logoRect.right,
          lessThanOrEqualTo(innerPaddedRect.right + 0.1),
        );
        expect(logoRect.top, greaterThanOrEqualTo(innerPaddedRect.top - 0.1));
        expect(
          logoRect.bottom,
          lessThanOrEqualTo(innerPaddedRect.bottom + 0.1),
        );
        expect(find.text('Brand 1'), findsNothing);
        expect(find.text('Brand 2'), findsNothing);

        // after_brands banner renders immediately below Brands section (not duplicated in home_bottom).
        expect(
          find.byKey(const ValueKey('banner_slot_after_brands')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('banner_slot_home_bottom')),
          findsNothing,
        );
        final brandsRect = tester.getRect(
          find.byKey(const ValueKey('home_brands_section')),
        );
        final bannerRect = tester.getRect(
          find.byKey(const ValueKey('banner_slot_after_brands')),
        );
        expect(bannerRect.top, greaterThanOrEqualTo(brandsRect.bottom - 1));

        // Scrolling reveals brands past 6 (proving no 6-brand limit).
        await tester.drag(
          listFinder,
          Offset(locale == 'ar' ? 1200 : -1200, 0),
        );
        await tester.pumpAndSettle();
        final lastBrand = find.byKey(const ValueKey('brand_card_10'));
        expect(lastBrand.hitTestable(), findsOneWidget);
        expect(find.text('Brand 10'), findsNothing);
        await tester.tap(lastBrand);
        await tester.pumpAndSettle();
        expect(openedBrandArgs?.initialParams.brandId, 10);
        expect(openedBrandArgs?.title, 'Brand 10');
        await router.maybePop();
        await tester.pumpAndSettle();

        // Tapping "See More" opens AllBrandsScreen without a duplicate API call.
        final callsBeforeSeeMore = remote.getBrandsCalls;
        await tester.tap(find.text(S.current.seeMore));
        await tester.pumpAndSettle();
        expect(find.byType(AllBrandsScreen), findsOneWidget);
        expect(find.text('Brand 1'), findsOneWidget);
        expect(remote.getBrandsCalls, callsBeforeSeeMore);

        // Tapping a brand opens AllProductsRoute with brandId filter.
        await tester.tap(find.byKey(const ValueKey('all_brand_card_1')));
        await tester.pumpAndSettle();
        expect(find.text('BrandProductsDestination'), findsOneWidget);
        expect(openedBrandArgs?.initialParams.brandId, 1);
        expect(openedBrandArgs?.title, 'Brand 1');
      },
    );
  }

  testWidgets(
    'hides Brands section when empty and falls back after_brands banner to home_bottom without duplication',
    (tester) async {
      final afterBrandsBannerUrl = _seedImage(
        'https://example.invalid/after_brands_empty.png',
        width: 800,
        height: 300,
      );

      final brandsCompleter = Completer<List<BrandModel>>()
        ..complete(const []);
      final remote = _FakeBrandProductRemote(brandsCompleter);
      final repo = ProductRepositoryImpl(productRemoteDataSource: remote);
      final brandCubit = BrandCubit(repo)..getBrands();
      addTearDown(brandCubit.close);

      final sectionsCubit = HomeProductSectionsCubit(repo);
      addTearDown(sectionsCubit.close);

      final bannersCubit = BannersCubit(
        MainRepositoryImpl(
          mainRemoteDataSource: _FakeMainRemote([
            BannersModel(
              id: 88,
              type: 'banner',
              position: 'after_brands',
              displayOrder: 1,
              image: afterBrandsBannerUrl,
            ),
          ]),
        ),
      );
      addTearDown(bannersCubit.close);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider.value(value: brandCubit),
            BlocProvider.value(value: sectionsCubit),
            BlocProvider.value(value: bannersCubit),
          ],
          child: ScreenUtilInit(
            designSize: const Size(360, 850),
            builder: (_, _) => MaterialApp(
              locale: const Locale('en'),
              supportedLocales: S.delegate.supportedLocales,
              localizationsDelegates: const [
                S.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const Scaffold(
                body: CustomScrollView(
                  slivers: [
                    HomeBrandsSection(),
                    HomeBrandsBannerSliver(),
                    HomeBottomBannerSliver(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('home_brands_section')), findsNothing);
      expect(
        find.byKey(const ValueKey('banner_slot_after_brands')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('banner_slot_home_bottom')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('dynamic_banner_banner:id:88')),
        findsOneWidget,
      );
    },
  );
}
