import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/features/location/data/models/response/my_address.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/cart_item_design.dart';
import 'package:bond/features/orders/presentation/widgets/cart/payment/price_cart_design.dart';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/config/theme/color_scheme.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/data/models/response/product_promotion_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/details/product_details_cubit.dart';
import 'package:bond/features/product/presentation/widgets/common/product_catalog_price.dart';
import 'package:bond/features/product/presentation/widgets/product/product_item_widget.dart';
import 'package:bond/features/product/presentation/widgets/product/product_item_horizontal_widget.dart';
import 'package:bond/features/product/presentation/widgets/product/product_list_item_widget.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_brand_card.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_details_body.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_price_section.dart';
import 'package:bond/generated/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _UnusedProductSource implements ProductRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedOrderSource implements OrderRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DetailsRepository extends ProductRepositoryImpl {
  final List<num> ids = [];
  final List<Completer<Either<Failure, ProductModel>>> responses = [];
  _DetailsRepository() : super(productRemoteDataSource: _UnusedProductSource());

  @override
  Future<Either<Failure, ProductModel>> getProductDetails(num id) {
    ids.add(id);
    final completer = Completer<Either<Failure, ProductModel>>();
    responses.add(completer);
    return completer.future;
  }
}

ProductModel product({
  num id = 1,
  num? promoPrice,
  List<ProductPromotionModel> offers = const [],
}) => ProductModel(
  id: id,
  title: 'Product',
  salePrice: 100,
  promoPrice: promoPrice,
  promotions: offers,
  currentStock: '10',
  images: [],
  featureImage: null,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CartCubit cart;
  late SharedPreferences prefs;
  late _DetailsRepository repository;
  late ProductDetailsCubit details;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cart = CartCubit(
      OrderRepositoryImpl(
        orderRemoteDataSource: _UnusedOrderSource(),
        orderLocaleDataSource: OrderLocaleDataSourceImpl(
          sharedPreferences: prefs,
        ),
      ),
      prefs,
    );
    repository = _DetailsRepository();
    details = ProductDetailsCubit(repository);
    ApiConfig.isGuest = false;
  });
  tearDown(() async {
    await details.close();
    await cart.close();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String language = 'en',
    bool dark = false,
    double width = 360,
  }) async {
    tester.view.physicalSize = Size(width, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SizeConfig.screenWidth = width;
    SizeConfig.bodyHeight = 794;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 850),
        builder: (context, _) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cart),
            BlocProvider.value(value: details),
          ],
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              colorScheme: dark ? AppColorScheme.dark : AppColorScheme.light,
            ),
            home: Scaffold(body: Center(child: child)),
          ),
        ),
      ),
    );
    if (details.state.isLoading) {
      await tester.pump(const Duration(milliseconds: 400));
    } else {
      await tester.pumpAndSettle();
    }
  }

  for (final price in [220.5, 220.55]) {
    testWidgets('catalog and cart preserve fractional price $price', (
      tester,
    ) async {
      final item = product()
        ..salePrice = price
        ..oldPrice = 250.75
        ..discountPercentage = 10;
      await pump(tester, ProductPriceSection(product: item));
      expect(find.text('$price EGP'), findsOneWidget);
      expect(find.text('250.75 EGP'), findsOneWidget);

      await pump(tester, ProductCatalogPrice(product: item));
      expect(find.text('$price EGP'), findsOneWidget);

      final line = CartItem(
        productId: item.id,
        qty: 1,
        stock: 10,
        price: price,
        currentItemPrice: price,
        productModel: item,
      );
      await cart.addToCart(line);
      await pump(
        tester,
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: CartItemDesign(cartItem: line, onDelete: (_) {}),
            ),
            PriceCartDesign(
              myAddress: MyAddress(
                city: GenericModel(id: 1, title: 'Cairo', shippingPrice: 61),
              ),
              deliveryMethod: DeliveryMethod.home_delivery,
            ),
          ],
        ),
      );
      expect(find.text('$price EGP'), findsNWidgets(2));
      expect(find.text('${price + 61} EGP'), findsOneWidget);
      expect(find.text('221 EGP'), findsNothing);
      expect(cart.amount, price);
      expect(tester.takeException(), isNull);
    });
  }

  for (final value in [null, 0, 75.25]) {
    testWidgets(
      'catalog handles promo price $value without changing source values',
      (tester) async {
        final item = product(promoPrice: value);
        await pump(tester, ProductCatalogPrice(product: item));
        expect(
          find.text(
            value == null ? '100.0 EGP' : '${value.toStringAsFixed(2)} EGP',
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('catalog-reference-price')),
          value == null ? findsNothing : findsOneWidget,
        );
        expect(item.salePrice, 100);
        expect(item.promoPrice, value);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'bundle membership without promo price does not cross out sale price',
    (tester) async {
      final item = product(
        offers: [
          ProductPromotionModel(id: 11, type: 'bundle', label: 'Bundle'),
        ],
      );
      await pump(
        tester,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProductCatalogPrice(product: item),
            ProductPromotionLabels(product: item),
          ],
        ),
      );
      expect(find.text('100.0 EGP'), findsOneWidget);
      expect(find.text('Bundle'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('catalog-reference-price')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'legacy old price and discount are retained when promo price is null',
    (tester) async {
      final item = product()
        ..oldPrice = 125
        ..discountPercentage = 20;
      await pump(tester, ProductPriceSection(product: item));
      expect(find.text('100 EGP'), findsOneWidget);
      expect(find.text('125 EGP'), findsOneWidget);
      expect(find.text('20%'), findsOneWidget);
    },
  );

  testWidgets(
    'promotional price uses sale reference and backend label, not legacy percentage',
    (tester) async {
      final item =
          product(
              promoPrice: 75,
              offers: [
                ProductPromotionModel(
                  id: 4,
                  type: 'direct_discount',
                  label: '20% off',
                ),
              ],
            )
            ..oldPrice = 125
            ..discountPercentage = 20;
      await pump(tester, ProductPriceSection(product: item));
      expect(find.text('75.00 EGP'), findsOneWidget);
      expect(find.text('100.00 EGP'), findsOneWidget);
      expect(find.text('20% off'), findsOneWidget);
      expect(find.text('125 EGP'), findsNothing);
      expect(find.text('20%'), findsNothing);
    },
  );

  for (final language in ['en', 'ar']) {
    for (final dark in [false, true]) {
      for (final variation in ['grid', 'horizontal', 'list']) {
        testWidgets(
          '$variation supports multiple long offers, $language, dark=$dark',
          (tester) async {
            final item = product(
              promoPrice: 75.25,
              offers: [
                ProductPromotionModel(
                  id: 4,
                  type: 'direct_discount',
                  label: '20% off a very long promotion label',
                ),
                ProductPromotionModel(
                  id: 11,
                  type: 'bundle',
                  label: 'عرض الباقة مع عنوان طويل للغاية',
                ),
              ],
            );
            final card = switch (variation) {
              'grid' => SizedBox(
                width: 145,
                height: 200,
                child: ProductItemWidget(
                  product: item,
                  index: 0,
                  isLiked: false,
                  onFavTapped: (_) {},
                ),
              ),
              'horizontal' => SizedBox(
                width: 148,
                height: 260,
                child: ProductItemHorizontalWidget(
                  product: item,
                  index: 0,
                  isLiked: false,
                  onFavTapped: (_) {},
                ),
              ),
              _ => SizedBox(
                width: 320,
                child: ProductListItemWidget(
                  product: item,
                  index: 0,
                  isLiked: false,
                  onFavTapped: (_) {},
                ),
              ),
            };
            await pump(
              tester,
              card,
              language: language,
              dark: dark,
              width: 320,
            );
            expect(find.byType(ProductCatalogPrice), findsOneWidget);
            expect(find.byType(Tooltip), findsNWidgets(2));
            expect(
              find.text('20% off a very long promotion label'),
              findsOneWidget,
            );
            expect(
              find.text('عرض الباقة مع عنوان طويل للغاية'),
              findsOneWidget,
            );
            final textContext = tester.element(
              find.byType(ProductCatalogPrice),
            );
            expect(
              Directionality.of(textContext),
              language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            );
            expect(repository.ids, isEmpty);
            await tester.pump();
            expect(repository.ids, isEmpty);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('empty/blank labels do not create artificial badges', (
    tester,
  ) async {
    await pump(
      tester,
      ProductPromotionLabels(
        product: product(offers: [ProductPromotionModel(label: '  ')]),
      ),
    );
    expect(find.byType(Tooltip), findsNothing);
  });

  for (final variation in ['grid', 'horizontal']) {
    testWidgets(
      '$variation Add to Cart retains sale price despite promotional display',
      (tester) async {
        final item = product(promoPrice: 0);
        await pump(
          tester,
          SizedBox(
            width: 180,
            height: 280,
            child: variation == 'grid'
                ? ProductItemWidget(
                    product: item,
                    index: 0,
                    isLiked: false,
                    onFavTapped: (_) {},
                  )
                : ProductItemHorizontalWidget(
                    product: item,
                    index: 0,
                    isLiked: false,
                    onFavTapped: (_) {},
                  ),
          ),
        );
        await tester.tap(find.byKey(const ValueKey('add_to_cart')));
        await tester.pumpAndSettle();
        expect(cart.cartList.single.currentItemPrice, 100);
        expect(cart.cartList.single.price, 100);
        expect(cart.amount, 100);
        expect(prefs.getStringList('cartList'), isNotEmpty);
        expect(repository.ids, isEmpty);
        // Dismiss any existing success flushbar timers before disposing the tree.
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );
  }

  test(
    'details seeds immediately, deduplicates requests and preserves cart draft prices',
    () async {
      final seed = product(promoPrice: 80);
      final pending = details.getProductDetails(id: 1, productModel: seed);
      final draft = details.state.data!;
      expect(details.catalogProduct, same(seed));
      expect(details.state.isLoading, isTrue);
      expect(
        identical(
          pending,
          details.getProductDetails(id: 1, productModel: seed),
        ),
        isTrue,
      );
      expect(repository.ids, [1]);
      details.updateCartItem(item: draft.copyWith(qty: 3, price: 300));
      final fresh = product(promoPrice: 60)..salePrice = 120;
      repository.responses.single.complete(Right(fresh));
      await pending;
      expect(details.catalogProduct, same(fresh));
      expect(details.state.data!.qty, 3);
      expect(details.state.data!.price, 300);
      expect(details.state.data!.currentItemPrice, 100);
      details.updateCartItem(
        item: draft,
      ); // A late saved-cart snapshot must not replace display data.
      expect(details.catalogProduct, same(fresh));
      await details.getProductDetails(id: 1, productModel: seed);
      expect(repository.ids, [1]);
    },
  );

  test('failed initial refresh preserves the passed catalog product', () async {
    final seed = product(promoPrice: 80);
    final pending = details.getProductDetails(id: 1, productModel: seed);
    repository.responses.single.complete(
      const Left(ServerFailure(error: 'Offline', code: 0)),
    );
    await pending;
    expect(details.catalogProduct, same(seed));
    expect(details.state.isFailure, isTrue);
    expect(details.state.error, 'Offline');
    expect(details.state.data!.currentItemPrice, 100);
  });

  test(
    'returning to an earlier product invalidates intervening requests',
    () async {
      final first = details.getProductDetails(id: 1, productModel: product());
      repository.responses[0].complete(Right(product(promoPrice: 80)));
      await first;
      final second = details.getProductDetails(
        id: 2,
        productModel: product(id: 2),
      );
      final third = details.getProductDetails(id: 1, productModel: product());
      repository.responses[2].complete(Right(product(promoPrice: 60)));
      await third;
      repository.responses[1].complete(
        const Left(ServerFailure(error: 'Late error', code: 0)),
      );
      await second;
      expect(details.catalogProduct!.id, 1);
      expect(details.catalogProduct!.promoPrice, 60);
      expect(details.state.isSuccess, isTrue);
    },
  );

  testWidgets('details Add to Cart preserves purchasing price after refresh', (
    tester,
  ) async {
    final seed = product(promoPrice: 80);
    final pending = details.getProductDetails(id: 1, productModel: seed);
    repository.responses.single.complete(
      Right(product(promoPrice: 60)..salePrice = 120),
    );
    await pending;
    await pump(tester, ProductDetailsBody(productModel: seed));
    expect(find.text('60.00 EGP'), findsWidgets);
    await tester.tap(find.text(S.current.addToCart));
    await tester.pumpAndSettle();
    expect(cart.cartList.single.currentItemPrice, 100);
    expect(cart.cartList.single.price, 100);
    expect(cart.amount, 100);
    expect(prefs.getStringList('cartList'), isNotEmpty);
    expect(repository.ids, [1]);
  });

  test(
    'details ignores out-of-order responses and responses after close',
    () async {
      final first = details.getProductDetails(id: 1, productModel: product());
      final second = details.getProductDetails(
        id: 2,
        productModel: product(id: 2),
      );
      repository.responses[1].complete(Right(product(id: 2, promoPrice: 50)));
      await second;
      repository.responses[0].complete(Right(product(promoPrice: 20)));
      await first;
      expect(details.catalogProduct!.id, 2);
      expect(details.catalogProduct!.promoPrice, 50);
      final third = details.getProductDetails(id: 2, forceRefresh: true);
      await details.close();
      repository.responses[2].complete(Right(product(id: 2, promoPrice: 0)));
      await third;
      expect(details.catalogProduct!.promoPrice, 50);
    },
  );

  testWidgets(
    'details refresh updates all displayed data, preserves seed on failure, and retries',
    (tester) async {
      final seed = product(promoPrice: 80);
      final pending = details.getProductDetails(id: 1, productModel: seed);
      await pump(tester, ProductDetailsBody(productModel: seed));
      expect(find.text('80.00 EGP'), findsWidgets);
      repository.responses[0].complete(
        Right(
          product(
            promoPrice: 60,
            offers: [ProductPromotionModel(id: 4, label: 'Fresh offer')],
          )..title = 'Fresh product',
        ),
      );
      await pending;
      await tester.pumpAndSettle();
      expect(find.text('60.00 EGP'), findsWidgets);
      expect(find.text('Fresh offer'), findsOneWidget);
      expect(find.text('80.00 EGP'), findsNothing);
      expect(find.text('Fresh product'), findsWidgets);
      expect(repository.ids, [1]);
      final failed = details.getProductDetails(id: 1, forceRefresh: true);
      repository.responses[1].complete(
        const Left(ServerFailure(error: 'Offline', code: 0)),
      );
      await failed;
      await tester.pumpAndSettle();
      expect(find.text('Offline'), findsOneWidget);
      expect(find.text('60.00 EGP'), findsWidgets);
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump();
      expect(repository.ids, [1, 1, 1]);
      repository.responses[2].complete(Right(product(promoPrice: 55)));
      await tester.pumpAndSettle();
      expect(find.text('55.00 EGP'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('details show the refreshed brand and its logo once', (
    tester,
  ) async {
    const logoUrl = 'https://example.test/brand.png';
    final provider = CachedNetworkImageProvider(logoUrl);
    final cache = PaintingBinding.instance.imageCache;
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(Colors.indigo, BlendMode.src);
    final picture = recorder.endRecording();
    cache.putIfAbsent(
      provider,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: picture.toImageSync(40, 20))),
      ),
    );
    picture.dispose();
    addTearDown(() => cache.evict(provider));

    final seed = product()
      ..brand = const GenericModel(id: 7, title: 'Original brand');
    final pending = details.getProductDetails(id: 1, productModel: seed);
    await pump(tester, ProductDetailsBody(productModel: seed));
    expect(find.text('Original brand'), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);

    final refreshed = ProductModel.fromJson(
      json: {
        ...seed.toJson(),
        'brand': {'id': 7, 'name': 'Updated brand', 'image': logoUrl},
      },
      isRemote: true,
    );
    repository.responses.single.complete(Right(refreshed));
    await pending;
    await tester.pumpAndSettle();

    final card = find.byType(ProductBrandCard);
    expect(card, findsOneWidget);
    expect(find.text('Original brand'), findsNothing);
    expect(find.text('Updated brand'), findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (widget) => widget is RawImage && widget.image != null,
        ),
      ),
      findsOneWidget,
    );
    expect(
      tester.getRect(card).top,
      greaterThan(tester.getRect(find.text('Product')).top),
    );
    expect(
      ProductModel.fromJson(
        json: refreshed.toJson(),
        isRemote: false,
      ).brandLogoUrl,
      logoUrl,
    );
    expect(tester.takeException(), isNull);
  });
}
