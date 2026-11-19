import 'dart:async';
import 'dart:convert';

import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/core/utils/app_strings.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/models/request/bundle_cart_item.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/response/coupon_model.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/bundle_cart_item_design.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/cart_body.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/empty_cart_design.dart';
import 'package:bond/features/orders/presentation/widgets/cart/payment/price_cart_design.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/promotions/data/models/response/bundle_component_model.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/generated/l10n.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Remote extends OrderRemoteDataSource {
  final List<CartParams> orders = [];
  Completer<CouponModel>? coupon;

  @override
  Future<Orders> placeOrder({required CartParams placeOrderModel}) async {
    orders.add(placeOrderModel);
    return Orders(id: 10, total: 100);
  }

  @override
  Future<CouponModel> applyPromoCode({
    required String code,
    required num amount,
  }) async => coupon == null
      ? CouponModel(isValid: true, amount: 10)
      : await coupon!.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DelayedRepository extends OrderRepositoryImpl {
  Completer<Either<Failure, List<BundleCartItem>>>? restore;
  _DelayedRepository(OrderLocaleDataSource local, OrderRemoteDataSource remote)
    : super(orderLocaleDataSource: local, orderRemoteDataSource: remote);

  @override
  Future<Either<Failure, List<BundleCartItem>>> getBundleCartList() =>
      restore?.future ?? super.getBundleCartList();
}

class _DelayedPreferences implements SharedPreferences {
  final Map<String, Object> values = {};
  final List<Completer<bool>> writes = [];
  int removes = 0;

  @override
  Object? get(String key) => values[key];
  @override
  String? getString(String key) => values[key] as String?;
  @override
  bool? getBool(String key) => values[key] as bool?;
  @override
  Future<bool> setStringList(String key, List<String> value) {
    values[key] = List<String>.from(value);
    final pending = Completer<bool>();
    writes.add(pending);
    return pending.future;
  }

  @override
  Future<bool> remove(String key) async {
    removes++;
    values.remove(key);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

BundleModel bundle({
  int id = 8,
  num? stock = 10,
  num? limit,
  bool exclusive = false,
}) => BundleModel(
  id: id,
  title: 'Bundle $id',
  price: 220.25,
  availableUnits: stock,
  maxApplicationsPerOrder: limit,
  perCustomerLimit: 1,
  isExclusive: exclusive,
  combinableWithCoupons: false,
  components: [
    BundleComponentModel(
      productId: 8,
      title: 'Nested product',
      quantity: 2,
      unitPrice: 100,
    ),
  ],
);

CartItem product({int id = 8}) => CartItem(
  productId: id,
  qty: 1,
  price: 100,
  currentItemPrice: 100,
  stock: 10,
  productModel: ProductModel(
    id: id,
    title: 'Loose product',
    salePrice: 100,
    currentStock: '10',
    totalViews: '0',
    totalReviews: '0',
    images: const [],
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late OrderLocaleDataSourceImpl local;
  late _Remote remote;
  late _DelayedRepository repository;
  late CartCubit cart;

  setUpAll(() async {
    await S.load(const Locale('en'));
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    local = OrderLocaleDataSourceImpl(sharedPreferences: prefs);
    remote = _Remote();
    repository = _DelayedRepository(local, remote);
    cart = CartCubit(repository, prefs);
    ApiConfig.isGuest = false;
  });
  tearDown(() async {
    await cart.close();
  });

  test(
    'old product JSON restores unchanged and retains normal mutation rules',
    () async {
      final json = product().toJson();
      (json['product'] as Map)['total_views'] = '0';
      (json['product'] as Map)['total_reviews'] = '0';
      await prefs.setStringList('cartList', [jsonEncode(json)]);
      await cart.getCartData();
      expect(cart.cartList.single.toJson(), json);
      expect(cart.bundleCartList, isEmpty);
      await cart.addToCart(product());
      expect(cart.cartList.single.qty, 2);
      expect(cart.amount, 200);
      final priorList = cart.state.data!.cartList;
      await cart.setQuantity(productId: '8', isIncrease: true);
      expect(priorList.single.qty, 2);
      expect(cart.cartList.single.qty, 3);
      expect(cart.cartList.single.price, 300);
      await cart.setQuantity(productId: '8', isIncrease: false);
      expect(cart.amount, 200);
      await cart.deleteItemFromCart(id: '8');
      expect(cart.isEmpty, isTrue);
      expect(prefs.getStringList('cartList'), isEmpty);
    },
  );

  test(
    'adding and repeating a bundle uses promotion identity with observable state',
    () async {
      final statuses = <BaseStatus>[];
      final subscription = cart.stream.listen(
        (state) => statuses.add(state.status),
      );
      await cart.addBundle(bundle());
      final prior = cart.state.data!.bundleCartList;
      await cart.addBundle(bundle());
      expect(cart.bundleCartList, hasLength(1));
      expect(cart.bundleCartList.single.quantity, 2);
      expect(prior.single.quantity, 1);
      expect(cart.cartList, isEmpty);
      expect(cart.amount, 0);
      expect(cart.state.data!.badgeCount, 2);
      expect(statuses, isNot(contains(BaseStatus.loading)));
      await subscription.cancel();
    },
  );

  test(
    'bundle quantity increase, decrease, zero removal and explicit deletion',
    () async {
      await cart.addBundle(bundle());
      await cart.setBundleQuantity(promotionId: 8, isIncrease: true);
      expect(cart.bundleCartList.single.quantity, 2);
      await cart.setBundleQuantity(promotionId: 8, isIncrease: false);
      await cart.setBundleQuantity(promotionId: 8, isIncrease: false);
      expect(cart.isEmpty, isTrue);
      await cart.addBundle(bundle());
      await cart.addBundle(bundle(id: 9));
      await cart.removeBundle(promotionId: 8);
      expect(cart.bundleCartList.single.promotionId, 9);
    },
  );

  test(
    'separate keys and snapshots restore after restart without duplication',
    () async {
      await cart.addToCart(product());
      final productStorage = prefs.getStringList('cartList');
      await cart.addBundle(bundle());
      await cart.addBundle(bundle());
      expect(prefs.getStringList('cartList'), productStorage);
      expect(prefs.getStringList('bundleCartList'), hasLength(1));
      final restarted = CartCubit(repository, prefs);
      addTearDown(restarted.close);
      await restarted.getCartData();
      await restarted.getCartData();
      expect(restarted.cartList, hasLength(1));
      expect(restarted.bundleCartList, hasLength(1));
      expect(restarted.bundleCartList.single.quantity, 2);
      expect(restarted.bundleCartList.single.isSnapshotStale, isTrue);
      expect(restarted.bundleCartList.single.snapshot.price, 220.25);
      expect(restarted.state.data!.badgeCount, 3);
    },
  );

  for (final bundleFirst in [false, true]) {
    test(
      'mixed cart remains independent with same IDs, bundle first=$bundleFirst',
      () async {
        if (bundleFirst) {
          await cart.addBundle(bundle());
        }
        await cart.addToCart(product());
        if (!bundleFirst) {
          await cart.addBundle(bundle());
        }
        expect(cart.cartList.single.productId, 8);
        expect(cart.bundleCartList.single.promotionId, 8);
        expect(
          cart.bundleCartList.single.snapshot.components.single.productId,
          8,
        );
        expect(cart.cartList, hasLength(1));
        expect(cart.amount, 100);
        expect(cart.state.data!.totalCount, 1);
        expect(cart.state.data!.badgeCount, 2);
        await cart.deleteItemFromCart(id: '8');
        expect(cart.isEmpty, isFalse);
        expect(cart.bundleCartList, hasLength(1));
        await cart.removeBundle(promotionId: 8);
        expect(cart.isEmpty, isTrue);
      },
    );
  }

  test('removing last bundle keeps products and their totals', () async {
    await cart.addBundle(bundle());
    await cart.addToCart(product());
    await cart.clearBundles();
    expect(cart.hasBundles, isFalse);
    expect(cart.isEmpty, isFalse);
    expect(cart.amount, 100);
    expect(cart.cartList, hasLength(1));
  });

  test(
    'malformed cache skips invalid records and preserves valid selections',
    () async {
      final valid = BundleCartItem(
        promotionId: 8,
        quantity: 2,
        snapshot: bundle(),
      ).toJson();
      await prefs.setStringList('bundleCartList', [
        'not json',
        'null',
        '[]',
        '{}',
        jsonEncode({'promotion_id': 2, 'quantity': -1}),
        jsonEncode(valid),
        jsonEncode(valid),
        jsonEncode({
          'promotion_id': 9,
          'quantity': 1,
          'bundle': {'price': 'broken'},
        }),
      ]);
      await cart.restoreBundles();
      expect(cart.bundleCartList, hasLength(2));
      expect(cart.bundleCartList.first.quantity, 2);
      expect(cart.bundleCartList.last.snapshot.title, isNull);
      await prefs.setString('bundleCartList', 'wrong storage type');
      await cart.restoreBundles();
      expect(cart.bundleCartList, isEmpty);
    },
  );

  test(
    'stale stock, limits, exclusivity and customer usage never delete selections',
    () async {
      final snapshot = BundleCartItem(
        promotionId: 8,
        quantity: 3,
        snapshot: bundle(stock: 0, limit: 1, exclusive: true),
      );
      await prefs.setStringList('bundleCartList', [
        jsonEncode(snapshot.toJson()),
      ]);
      await cart.restoreBundles();
      expect(cart.bundleCartList.single.quantity, 3);
      expect(
        await cart.setBundleQuantity(promotionId: 8, isIncrease: true),
        isTrue,
      );
      expect(cart.bundleCartList.single.quantity, 4);
      expect(cart.bundleCartList.single.snapshot.perCustomerLimit, 1);
      expect(cart.bundleCartList.single.snapshot.isExclusive, isTrue);
    },
  );

  test(
    'known fresh stock and per-order limits constrain quantity without customer rules',
    () async {
      expect(await cart.addBundle(bundle(stock: 0)), isFalse);
      expect(
        await cart.addBundle(bundle(stock: 5, limit: 2, exclusive: true)),
        isTrue,
      );
      expect(
        await cart.addBundle(bundle(stock: 5, limit: 2, exclusive: true)),
        isTrue,
      );
      expect(
        await cart.setBundleQuantity(promotionId: 8, isIncrease: true),
        isFalse,
      );
      expect(await cart.addBundle(bundle(id: 9, exclusive: true)), isTrue);
      expect(cart.bundleCartList, hasLength(2));
      expect(
        cart.bundleCartList.first.quantity,
        2,
      ); // per_customer_limit=1 is not remaining allowance.
    },
  );

  test(
    'rapid bundle edits persist the final selection without lost updates',
    () async {
      await cart.restoreBundles();
      final edits = [
        for (var i = 0; i < 20; i++) cart.addBundle(bundle(stock: null)),
      ];
      await Future.wait(edits);
      expect(cart.bundleCartList.single.quantity, 20);
      final restored = await local.getBundleCartList();
      expect(restored.single.quantity, 20);
      await Future.wait([
        cart.removeBundle(promotionId: 8),
        cart.addBundle(bundle(id: 9)),
      ]);
      expect((await local.getBundleCartList()).single.promotionId, 9);
    },
  );

  test('persisted selections are loaded before a first mutation', () async {
    await local.saveBundleCartList(
      bundles: [
        BundleCartItem(promotionId: 8, quantity: 2, snapshot: bundle()),
      ],
    );
    await cart.addBundle(bundle(id: 9));
    expect(cart.bundleCartList.map((item) => item.promotionId), [8, 9]);
  });

  test('late restoration cannot overwrite a newer bundle selection', () async {
    await cart.restoreBundles();
    repository.restore = Completer();
    final restoring = cart.restoreBundles();
    await cart.addBundle(bundle());
    repository.restore!.complete(const Right([]));
    await restoring;
    expect(cart.bundleCartList.single.promotionId, 8);
  });

  test('clear cancels a mutation waiting for old restoration', () async {
    repository.restore = Completer();
    final adding = cart.addBundle(bundle());
    await cart.clearBundles();
    repository.restore!.complete(
      Right([
        BundleCartItem(promotionId: 9, quantity: 1, snapshot: bundle(id: 9)),
      ]),
    );
    expect(await adding, isFalse);
    expect(cart.bundleCartList, isEmpty);
    expect(prefs.containsKey('bundleCartList'), isFalse);
  });

  test(
    'clear cart removes both collections and coupon, including pending mutations',
    () async {
      await cart.addToCart(product());
      await cart.addBundle(bundle());
      await cart.applyCoupon(code: 'CODE', amount: 100);
      final adding = cart.addBundle(bundle(id: 9));
      final clearing = cart.clearCartOptimistically();
      await Future.wait([adding, clearing]);
      expect(cart.isEmpty, isTrue);
      expect(prefs.containsKey('cartList'), isFalse);
      expect(prefs.containsKey('bundleCartList'), isFalse);
      expect(prefs.containsKey('coupon'), isFalse);
      await cart.getCartData();
      expect(cart.isEmpty, isTrue);
    },
  );

  test('a bundle added after clear remains persisted', () async {
    await cart.addBundle(bundle());
    final clearing = cart.clearCartOptimistically();
    final adding = cart.addBundle(bundle(id: 9));
    await Future.wait([clearing, adding]);
    expect(cart.bundleCartList.single.promotionId, 9);
    expect((await local.getBundleCartList()).single.promotionId, 9);
  });

  test(
    'rapid product quantity changes retain every update with immutable lists',
    () async {
      await cart.addToCart(product());
      final original = cart.state.data!.cartList;
      await Future.wait([
        for (var i = 0; i < 10; i++)
          cart.setQuantity(productId: '8', isIncrease: true),
      ]);
      expect(original.single.qty, 1);
      expect(cart.cartList.single.qty, 11);
      expect(cart.amount, 1100);
      await Future.wait([
        cart.setQuantity(productId: '8', isIncrease: false),
        cart.addToCart(product(id: 9)),
      ]);
      expect(cart.cartList, hasLength(2));
      expect(cart.cartList.first.qty, 10);
      expect(cart.amount, 1100);
    },
  );

  test(
    'clear cannot replay an earlier product mutation or remove a later one',
    () async {
      await cart.addToCart(product());
      final earlier = cart.setQuantity(productId: '8', isIncrease: true);
      final clearing = cart.clearCartOptimistically();
      final later = cart.addToCart(product(id: 9));
      await Future.wait([earlier, clearing, later]);
      expect(cart.cartList.single.productId, 9);
      expect(cart.amount, 100);
      final restored = await local.getCartList();
      expect(restored.single.productId, 9);
    },
  );

  test('copyWith omission preserves coupons and explicit null clears them', () {
    final coupon = CouponModel(isValid: true, amount: 10, couponCode: 'CODE');
    final state = CartStateData(couponCode: 'CODE', couponModel: coupon);
    expect(state.copyWith(amount: 100).couponCode, 'CODE');
    expect(state.copyWith().couponModel, same(coupon));
    expect(state.copyWith(couponCode: null).couponCode, isNull);
    expect(state.copyWith(couponModel: null).couponModel, isNull);
  });

  test(
    'bundle edits preserve applied coupon; removal clears memory and persistence',
    () async {
      await cart.applyCoupon(code: 'CODE', amount: 100);
      await cart.addBundle(bundle());
      expect(cart.couponCode, 'CODE');
      expect(cart.couponDiscount, 10);
      expect(prefs.containsKey('coupon'), isTrue);
      cart.deleteCoupon();
      expect(cart.couponCode, isNull);
      expect(cart.state.data!.couponModel, isNull);
      expect(cart.couponDiscount, 0);
      expect(prefs.containsKey('coupon'), isFalse);
      await cart.getCartData();
      expect(cart.couponCode, isNull);
    },
  );

  test(
    'explicit removal cannot be undone by an in-flight coupon response',
    () async {
      remote.coupon = Completer();
      final applying = cart.applyCoupon(code: 'CODE', amount: 100);
      cart.deleteCoupon();
      remote.coupon!.complete(CouponModel(isValid: true, amount: 10));
      await applying;
      expect(cart.couponCode, isNull);
      expect(prefs.containsKey('coupon'), isFalse);
    },
  );

  test(
    'product mutation coupon reset cannot reappear from persisted cache',
    () async {
      await cart.applyCoupon(code: 'CODE', amount: 100);
      await cart.addToCart(product());
      await cart.getCartData();
      expect(cart.couponCode, isNull);
      expect(cart.state.data!.couponModel, isNull);
      expect(prefs.containsKey('coupon'), isFalse);
    },
  );

  test(
    'bundle-containing legacy orders are blocked even before restoration',
    () async {
      await local.saveBundleCartList(
        bundles: [
          BundleCartItem(promotionId: 8, quantity: 1, snapshot: bundle()),
        ],
      );
      await cart.placeOrder(cart: CartParams(items: [product()]));
      expect(remote.orders, isEmpty);
      expect(cart.state.error, S.current.bundleCheckoutPending);
      expect(cart.state.isFailure, isTrue);
    },
  );

  test(
    'product-only order retains original payload and successful cleanup',
    () async {
      await cart.addToCart(product());
      final params = CartParams(items: cart.cartList, addressId: 1);
      final expected = params.toJson();
      await cart.placeOrder(cart: params);
      expect(remote.orders.single.toJson(), expected);
      expect(expected.containsKey('bundles'), isFalse);
      expect(cart.state.identifier, 'placeOrder');
      expect(cart.state.data!.orders!.id, 10);
      await cart.clearCartOptimistically();
      expect(cart.isEmpty, isTrue);
    },
  );

  test('logout preference clearing is respected on restoration', () async {
    await prefs.setString(AppStrings.userToken, 'token');
    await prefs.setBool(AppStrings.isGuest, false);
    await cart.addBundle(bundle());
    await cart.addToCart(product());
    await prefs.clear(); // Existing authentication logout semantics.
    await cart.getCartData();
    expect(cart.isEmpty, isTrue);
  });

  test(
    'a new-session selection cannot inherit the previous session bundles',
    () async {
      await prefs.setString(AppStrings.userToken, 'old-session');
      await cart.addBundle(bundle());
      await prefs.clear();
      await prefs.setString(AppStrings.userToken, 'new-session');
      await cart.addBundle(bundle(id: 9));
      expect(cart.bundleCartList.single.promotionId, 9);
      expect((await local.getBundleCartList()).single.promotionId, 9);
    },
  );

  test(
    'local clear-cart operation clears products and bundles together',
    () async {
      await cart.addToCart(product());
      await cart.addBundle(bundle());
      await local.clearCartUseCase();
      expect(prefs.containsKey('cartList'), isFalse);
      expect(prefs.containsKey('bundleCartList'), isFalse);
    },
  );

  test(
    'queued writes execute in order and clearing cannot be overwritten',
    () async {
      final delayed = _DelayedPreferences();
      final source = OrderLocaleDataSourceImpl(sharedPreferences: delayed);
      final one = BundleCartItem(
        promotionId: 8,
        quantity: 1,
        snapshot: bundle(),
      );
      final first = source.saveBundleCartList(bundles: [one]);
      final second = source.saveBundleCartList(
        bundles: [one.copyWith(quantity: 2)],
      );
      final clear = source.clearBundleCart();
      await Future<void>.delayed(Duration.zero);
      expect(delayed.writes, hasLength(1));
      delayed.writes[0].complete(true);
      await first;
      await Future<void>.delayed(Duration.zero);
      expect(delayed.writes, hasLength(2));
      delayed.writes[1].complete(true);
      await second;
      await clear;
      expect(delayed.values.containsKey('bundleCartList'), isFalse);
      expect(delayed.removes, 1);
    },
  );

  test('a failed bundle write does not poison subsequent writes', () async {
    final delayed = _DelayedPreferences();
    final source = OrderLocaleDataSourceImpl(sharedPreferences: delayed);
    final one = BundleCartItem(promotionId: 8, quantity: 1, snapshot: bundle());
    final first = source.saveBundleCartList(bundles: [one]);
    final failure = expectLater(first, throwsStateError);
    final second = source.saveBundleCartList(
      bundles: [one.copyWith(quantity: 2)],
    );
    await Future<void>.delayed(Duration.zero);
    delayed.writes[0].complete(false);
    await failure;
    await Future<void>.delayed(Duration.zero);
    delayed.writes[1].complete(true);
    expect(await second, isTrue);
  });

  test('queued pre-logout writes cannot recreate cleared selections', () async {
    final delayed = _DelayedPreferences();
    delayed.values[AppStrings.userToken] = 'token';
    final source = OrderLocaleDataSourceImpl(sharedPreferences: delayed);
    final one = BundleCartItem(promotionId: 8, quantity: 1, snapshot: bundle());
    final first = source.saveBundleCartList(bundles: [one]);
    final second = source.saveBundleCartList(
      bundles: [one.copyWith(quantity: 2)],
    );
    await Future<void>.delayed(Duration.zero);
    delayed.values.clear();
    delayed.writes.single.complete(true);
    await Future.wait([first, second]);
    expect(delayed.writes, hasLength(1));
    expect(delayed.values, isEmpty);
  });

  Future<void> pumpCart(WidgetTester tester, {String language = 'en'}) async {
    await sl.reset();
    sl.registerSingleton<SharedPreferences>(prefs);
    tester.view.physicalSize = const Size(360, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SizeConfig.screenWidth = 360;
    SizeConfig.bodyHeight = 794;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 850),
        builder: (context, child) => BlocProvider.value(
          value: cart,
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const Scaffold(body: CartBody()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  for (final language in ['en', 'ar']) {
    testWidgets(
      'bundle-only cart renders nested components and guarded checkout in $language',
      (tester) async {
        await tester.runAsync(() => cart.addBundle(bundle()));
        await pumpCart(tester, language: language);
        expect(find.byType(EmptyCartDesign), findsNothing);
        expect(find.byType(BundleCartItemDesign), findsOneWidget);
        expect(find.text('Nested product × 2'), findsOneWidget);
        expect(find.byType(PriceCartDesign), findsNothing);
        expect(find.text(S.current.bundleCheckoutPending), findsOneWidget);
        final button = find.byWidgetPredicate(
          (widget) =>
              widget is CustomButton && widget.text == S.current.placeOrder,
        );
        await tester.ensureVisible(button);
        expect(tester.widget<CustomButton>(button).isActive, isFalse);
        expect(remote.orders, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('removing last bundle restores cart empty state', (tester) async {
    await tester.runAsync(() => cart.addBundle(bundle()));
    await pumpCart(tester);
    await tester.tap(find.byTooltip(S.current.delete));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(EmptyCartDesign), findsOneWidget);
    expect(cart.state.data!.badgeCount, 0);
    // Allow the existing empty-state decorative-dot delays to finish.
    await tester.pump(const Duration(milliseconds: 700));
  });
}
