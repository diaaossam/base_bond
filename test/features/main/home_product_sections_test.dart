import 'dart:async';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/features/main/data/datasources/main_remote_data_source.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';
import 'package:bond/features/main/presentation/cubit/banner/banners_cubit.dart';
import 'package:bond/features/main/presentation/cubit/home_product_sections/home_product_sections_cubit.dart';
import 'package:bond/features/main/presentation/widget/home/home_product_section_widget.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/data/models/response/product_comparison_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/compare/compare_selection_cubit.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/product_item_horizontal_widget.dart';
import 'package:bond/generated/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeProductRemoteDataSource implements ProductRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  final List<ProductParams> requestedParams = [];
  final Map<String, List<Completer<List<ProductModel>>>> pendingByKey = {};
  Future<List<ProductModel>> Function(ProductParams params)? onGetProducts;

  String _key(ProductParams params) {
    if (params.isFeatured == true) return 'featured';
    if (params.isNewArrival == true) return 'newArrivals';
    if (params.isBestSeller == true) return 'bestSellers';
    return 'other';
  }

  @override
  Future<List<ProductModel>> getProducts(ProductParams params) {
    requestedParams.add(params);
    if (onGetProducts != null) {
      return onGetProducts!(params);
    }
    final completer = Completer<List<ProductModel>>();
    pendingByKey.putIfAbsent(_key(params), () => []).add(completer);
    return completer.future;
  }

  @override
  Future<String> toggleWishList(num productId) async => 'ok';

  @override
  Future<List<ProductModel>> getWishList() async => const [];

  @override
  Future<ProductComparison> compareProducts(List<num> ids) =>
      throw UnimplementedError();

  @override
  Future<List<GenericModel>> getActiveSubstances() =>
      throw UnimplementedError();

  @override
  Future<List<BrandModel>> getBrands({bool? featured, bool? hasProducts}) =>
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
  Future<Unit> notifyWhenAvailable(num productId) => throw UnimplementedError();
}

class _FakeMainRemoteDataSource implements MainRemoteDataSource {
  _FakeMainRemoteDataSource(this.banners);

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

class _StubCartCubit extends Cubit<BaseState<CartStateData>>
    implements CartCubit {
  _StubCartCubit() : super(BaseState.initial(data: const CartStateData()));

  @override
  Future<void> getCartData() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<ProductModel> _buildProducts(int count, {int idOffset = 1}) {
  return List.generate(
    count,
    (i) => ProductModel(
      id: idOffset + i,
      title: 'Product ${idOffset + i}',
      salePrice: 120 + i,
      oldPrice: 150 + i,
      currentStock: '10',
    ),
  );
}

String _seedCachedBannerImage(String url) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 800, 300),
    Paint()..color = Colors.indigo,
  );
  final picture = recorder.endRecording();
  final provider = CachedNetworkImageProvider(url);
  final cache = PaintingBinding.instance.imageCache;
  cache.evict(provider);
  cache.putIfAbsent(
    provider,
    () => OneFrameImageStreamCompleter(
      SynchronousFuture(ImageInfo(image: picture.toImageSync(800, 300))),
    ),
  );
  picture.dispose();
  addTearDown(() => cache.evict(provider));
  return url;
}

void main() {
  group('HomeProductSectionsCubit', () {
    test(
      'uses exact existing ProductParams, fetches concurrently, caps at 6 items, and keeps states independent',
      () async {
        final remote = _FakeProductRemoteDataSource();
        final repo = ProductRepositoryImpl(productRemoteDataSource: remote);
        final cubit = HomeProductSectionsCubit(repo);
        addTearDown(cubit.close);

        final loadFuture = cubit.loadAll();

        // All 3 requests started concurrently with exact ProductParams.
        expect(remote.requestedParams, hasLength(3));
        expect(remote.requestedParams[0].toJson(), {'page': 1, 'is_featured': 1, 'perPage': 6});
        expect(remote.requestedParams[1].toJson(), {
          'page': 1,
          'is_new_arrival': 1,
          'perPage': 6,
        });
        expect(remote.requestedParams[2].toJson(), {
          'page': 1,
          'is_best_seller': 1,
          'perPage': 6,
        });

        // Duplicate in-flight call does not trigger extra API calls.
        final duplicateFuture = cubit.loadAll();
        expect(remote.requestedParams, hasLength(3));

        // Featured returns 9 products -> capped to 6.
        remote.pendingByKey['featured']!.first.complete(_buildProducts(9));
        // New Arrivals returns empty -> hidden, banner falls back to home_bottom.
        remote.pendingByKey['newArrivals']!.first.complete(const []);
        // Best Sellers fails -> error state, banner falls back to home_bottom.
        remote.pendingByKey['bestSellers']!.first.completeError(
          Exception('Network error'),
        );

        await Future.wait([loadFuture, duplicateFuture]);

        expect(cubit.state.featured.status, BaseStatus.success);
        expect(cubit.state.featured.products, hasLength(6));
        expect(cubit.state.featured.isVisible, isTrue);

        expect(cubit.state.newArrivals.isEmpty, isTrue);
        expect(cubit.state.newArrivals.isVisible, isFalse);

        expect(cubit.state.bestSellers.isFailure, isTrue);
        expect(cubit.state.bestSellers.isVisible, isFalse);

        // Mounted banner slots include afterFeatured, exclude empty/failed sections.
        final mounted = cubit.state.mountedHomeBannerSlots;
        expect(mounted.contains(BannerPosition.afterFeatured), isTrue);
        expect(mounted.contains(BannerPosition.afterNewArrival), isFalse);
        expect(mounted.contains(BannerPosition.afterBestSeller), isFalse);

        // Retrying Best Sellers only fetches Best Sellers and preserves Featured.
        final retryFuture = cubit.loadSection(
          HomeProductSectionType.bestSellers,
          forceRefresh: true,
        );
        expect(remote.requestedParams, hasLength(4));
        expect(remote.requestedParams.last.toJson(), {
          'page': 1,
          'is_best_seller': 1,
          'perPage': 6,
        });
        remote.pendingByKey['bestSellers']!.last.complete(
          _buildProducts(4, idOffset: 200),
        );
        await retryFuture;

        expect(cubit.state.bestSellers.isVisible, isTrue);
        expect(cubit.state.bestSellers.products, hasLength(4));
        expect(cubit.state.featured.products, hasLength(6));
      },
    );

    test('joins an in-flight request during pull-to-refresh', () async {
      final remote = _FakeProductRemoteDataSource();
      final cubit = HomeProductSectionsCubit(
        ProductRepositoryImpl(productRemoteDataSource: remote),
      );
      addTearDown(cubit.close);
      final first = cubit.loadSection(HomeProductSectionType.featured);
      final refresh = cubit.loadSection(
        HomeProductSectionType.featured,
        forceRefresh: true,
      );
      expect(remote.requestedParams, hasLength(1));
      remote.pendingByKey['featured']!.single.complete(_buildProducts(2));
      await Future.wait([first, refresh]);
      expect(cubit.state.featured.products, hasLength(2));
    });
  });

  group('HomeProductSectionSliver & Banner Integration UI', () {
    for (final locale in ['en', 'ar']) {
      testWidgets(
        'renders sections, Show All navigation, retry, empty hiding, and banner fallback in $locale',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final featuredBannerUrl = _seedCachedBannerImage(
            'https://example.invalid/after_featured_$locale.png',
          );
          final newArrivalBannerUrl = _seedCachedBannerImage(
            'https://example.invalid/after_new_arrival_$locale.png',
          );

          final productRemote = _FakeProductRemoteDataSource();
          productRemote.onGetProducts = (params) async {
            if (params.isFeatured == true) {
              return _buildProducts(8, idOffset: 10);
            }
            if (params.isNewArrival == true) {
              return const [];
            }
            if (params.isBestSeller == true) {
              throw Exception('Failed');
            }
            return const [];
          };

          final productRepo = ProductRepositoryImpl(
            productRemoteDataSource: productRemote,
          );
          final sectionsCubit = HomeProductSectionsCubit(productRepo)
            ..loadAll();
          addTearDown(sectionsCubit.close);

          final bannersCubit = BannersCubit(
            MainRepositoryImpl(
              mainRemoteDataSource: _FakeMainRemoteDataSource([
                BannersModel(
                  id: 1,
                  type: 'banner',
                  position: 'after_featured',
                  displayOrder: 1,
                  image: featuredBannerUrl,
                ),
                BannersModel(
                  id: 2,
                  type: 'banner',
                  position: 'after_new_arrival',
                  displayOrder: 1,
                  image: newArrivalBannerUrl,
                ),
              ]),
            ),
          );
          addTearDown(bannersCubit.close);

          final wishlistCubit = WishlistCubit(productRepo);
          addTearDown(wishlistCubit.close);

          final CartCubit cartCubit = _StubCartCubit();
          addTearDown(cartCubit.close);

          final compareCubit = CompareSelectionCubit();
          addTearDown(compareCubit.close);

          AllProductsRouteArgs? openedListingArgs;
          final router = RootStackRouter.build(
            routes: [
              NamedRouteDef(
                name: 'Harness',
                path: '/',
                initial: true,
                builder: (_, _) => Scaffold(
                  body: CustomScrollView(
                    slivers: const [
                      HomeProductSectionSliver(
                        type: HomeProductSectionType.featured,
                      ),
                      HomeProductSectionBannerSliver(
                        type: HomeProductSectionType.featured,
                      ),
                      HomeProductSectionSliver(
                        type: HomeProductSectionType.newArrivals,
                      ),
                      HomeProductSectionBannerSliver(
                        type: HomeProductSectionType.newArrivals,
                      ),
                      HomeProductSectionSliver(
                        type: HomeProductSectionType.bestSellers,
                      ),
                      HomeProductSectionBannerSliver(
                        type: HomeProductSectionType.bestSellers,
                      ),
                      HomeBottomBannerSliver(),
                    ],
                  ),
                ),
              ),
              NamedRouteDef(
                name: AllProductsRoute.name,
                path: '/products',
                builder: (_, data) {
                  openedListingArgs = data.argsAs<AllProductsRouteArgs>();
                  return const Scaffold(body: Text('AllProductsDestination'));
                },
              ),
            ],
          );
          addTearDown(router.dispose);

          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                BlocProvider.value(value: sectionsCubit),
                BlocProvider.value(value: bannersCubit),
                BlocProvider.value(value: wishlistCubit),
                BlocProvider.value(value: cartCubit),
                BlocProvider.value(value: compareCubit),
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
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);

          // Featured is visible with capped 6 items (horizontal ListView builds visible items).
          expect(
            find.byKey(const ValueKey('section_content_featured')),
            findsOneWidget,
          );
          expect(sectionsCubit.state.featured.products, hasLength(6));
          expect(find.byType(ProductItemHorizontalWidget), findsWidgets);

          // New Arrivals is empty and hidden completely.
          expect(
            find.byKey(const ValueKey('section_content_newArrivals')),
            findsNothing,
          );
          expect(
            find.byKey(const ValueKey('section_error_newArrivals')),
            findsNothing,
          );

          // Best Sellers shows independent error + retry.
          expect(
            find.byKey(const ValueKey('section_error_bestSellers')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('section_retry_bestSellers')),
            findsOneWidget,
          );

          // Banner after_featured renders in its own slot; after_new_arrival falls back to home_bottom without duplication.
          expect(
            find.byKey(const ValueKey('banner_slot_after_featured')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('banner_slot_after_new_arrival')),
            findsNothing,
          );
          expect(
            find.byKey(const ValueKey('banner_slot_home_bottom')),
            findsOneWidget,
          );
          expect(
            find.byKey(const ValueKey('dynamic_banner_banner:id:2')),
            findsOneWidget,
          );

          // Tapping Show All on Featured navigates with isFeatured=true and page=1.
          await tester.tap(find.text(S.current.seeMore));
          await tester.pumpAndSettle();
          expect(find.text('AllProductsDestination'), findsOneWidget);
          expect(openedListingArgs?.initialParams.isFeatured, isTrue);
          expect(openedListingArgs?.initialParams.page, 1);
          expect(openedListingArgs?.initialParams.perPage, isNull);
          expect(openedListingArgs?.fromHome, isTrue);
          expect(openedListingArgs?.title, S.current.featured);
        },
      );
    }
  });
}
