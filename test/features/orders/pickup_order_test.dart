import 'dart:async';

import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/core/services/caching/common_caching.dart';
import 'package:bond/core/services/location/global_location_service.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/app/data/models/branches_model.dart';
import 'package:bond/features/app/data/repositories/app_repository.dart';
import 'package:bond/features/insurance_profile/presentation/cubit/branches/branches_cubit.dart';
import 'package:bond/features/insurance_profile/presentation/cubit/branches/branches_data_state.dart';
import 'package:bond/features/location/data/models/response/my_address.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:bond/features/orders/presentation/pages/order_details_page.dart';
import 'package:bond/features/orders/presentation/widgets/order_details/order_details_info.dart';
import 'package:bond/features/orders/presentation/widgets/cart/common/cart_body.dart';
import 'package:bond/features/orders/presentation/widgets/cart/delivery/cart_location_design.dart';
import 'package:bond/features/orders/presentation/widgets/cart/delivery/deleivery_option.dart';
import 'package:bond/features/orders/presentation/widgets/confirmation/order_receipt.dart';
import 'package:bond/features/orders/presentation/widgets/order_success_dialog.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/api_test_client.dart';

class _App implements AppRepositoryImpl {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Location implements GlobalLocationService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _branch = BranchesModel(
  id: 7,
  title: 'Pickup branch',
  address: 'Branch street',
);

class _Branches extends BranchesCubit {
  _Branches() : super(_App(), _Location());
  @override
  Future<void> findAndSetNearestBranch() async {
    emit(
      BaseState.success(
        data: BranchesDataState(branches: [_branch], nearestBranch: _branch),
      ),
    );
  }
}

class _Remote implements OrderRemoteDataSource {
  final requests = <CartParams>[];
  final response = Completer<Orders>();
  @override
  Future<Orders> placeOrder({required CartParams placeOrderModel}) {
    requests.add(placeOrderModel);
    return response.future;
  }

  @override
  Future<Orders> getOrderDetails({required int id}) async =>
      Orders.fromJson(orderJson());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> orderJson({String method = 'pharmacy_pickup'}) => {
  'id': 42,
  'order_number': 'ORD-42',
  'status': 'pending',
  'delivery_way': method,
  // An old address in a pickup response must not change its delivery method.
  'address': 'Saved home address',
  'address_data': {'id': 3, 'address': 'Saved home address'},
  'pharmacy_branch_id': method == 'pharmacy_pickup' ? 7 : null,
  'pharmacy_branch': method == 'pharmacy_pickup'
      ? {
          'id': 7,
          'title': 'Pickup branch',
          'address': 'Branch street',
          'lat': 30.1,
          'lng': 31.2,
        }
      : null,
  'payment_method': 'cash',
  'subtotal': 244.5,
  'shipping_price': method == 'pharmacy_pickup' ? 0 : 61,
  'total': method == 'pharmacy_pickup' ? 244.5 : 305.5,
  'notes': 'Order note',
  'items': [
    {
      'id': 1,
      'product': {'id': 10, 'title': 'ABILIFY'},
      'quantity': 1,
      'unit_price': 220.5,
      'total_price': 220.5,
    },
    {
      'id': 2,
      'product': {'id': 11, 'title': 'ABIMOL'},
      'quantity': 1,
      'unit_price': 24,
      'total_price': 24,
    },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeApiTests);
  late SharedPreferences prefs;
  late _Remote remote;
  late CartCubit cart;
  late _Branches branches;
  late OrderRepositoryImpl repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    await sl.reset();
    sl.registerSingleton<SharedPreferences>(prefs);
    remote = _Remote();
    repository = OrderRepositoryImpl(
      orderRemoteDataSource: remote,
      orderLocaleDataSource: OrderLocaleDataSourceImpl(
        sharedPreferences: prefs,
      ),
    );
    cart = CartCubit(repository, prefs);
    branches = _Branches();
    sl.registerFactory<OrderDetailsCubit>(() => OrderDetailsCubit(repository));
    ApiConfig.isGuest = false;
  });
  tearDown(() async {
    await cart.close();
    await branches.close();
    await sl.reset();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String locale = 'en',
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SizeConfig.screenWidth = 390;
    SizeConfig.bodyHeight = 790;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: cart),
            BlocProvider<BranchesCubit>.value(value: branches),
          ],
          child: MaterialApp(
            locale: Locale(locale),
            supportedLocales: S.delegate.supportedLocales,
            localizationsDelegates: const [
              S.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(body: child),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test(
    'pickup POST excludes cached address; delivery POST excludes stale branch',
    () async {
      final client = ApiTestClient();
      addTearDown(client.dispose);
      final source = OrderRemoteDataSourceImpl(dioConsumer: client.consumer);
      for (final method in DeliveryMethod.values) {
        client.body = {'data': orderJson(method: method.name)};
        final order = await source.placeOrder(
          placeOrderModel: CartParams(
            deliveryMethod: method,
            addressId: 3,
            pharmacyBranchId: 7,
            paymentType: PaymentType.cash,
            items: [CartItem(productId: 10, qty: 1)],
          ),
        );
        final body = client.requests.last.data as Map;
        expect(body['delivery_way'], method.name);
        expect(body['payment_method'], 'cash');
        expect(body['items'], isNotEmpty);
        expect(
          body.containsKey('address_id'),
          method == DeliveryMethod.home_delivery,
        );
        expect(
          body.containsKey('pharmacy_branch_id'),
          method == DeliveryMethod.pharmacy_pickup,
        );
        expect(order.deliveryMethod, method);
        expect(
          order.total,
          method == DeliveryMethod.pharmacy_pickup ? 244.5 : 305.5,
        );
      }
    },
  );

  test('pickup without a selected branch cannot submit', () async {
    await cart.placeOrder(
      cart: CartParams(deliveryMethod: DeliveryMethod.pharmacy_pickup),
    );
    expect(remote.requests, isEmpty);
    expect(cart.state.isFailure, isTrue);
    expect(cart.state.error, S.current.choosePharmacyBranch);
  });

  test(
    'older order responses use branch identity and do not invent missing delivery data',
    () {
      final json = orderJson()..remove('delivery_way');
      expect(
        Orders.fromJson(json).deliveryMethod,
        DeliveryMethod.pharmacy_pickup,
      );
      expect(
        Orders.fromJson({'address': 'Street'}).deliveryMethod,
        DeliveryMethod.home_delivery,
      );
      expect(Orders.fromJson({'id': 1}).deliveryMethod, isNull);
    },
  );

  test(
    'order details keep branch coordinates and reject unsafe delivery data',
    () {
      final pickup = Orders.fromJson(orderJson());
      expect(pickup.pharmacyBranch?.latitude, 30.1);
      expect(pickup.pharmacyBranch?.longitude, 31.2);
      expect(pickup.pharmacyBranch?.hasValidCoordinates, isTrue);
      expect(pickup.deliveryAddress, 'Branch street');
      expect(pickup.customerAddress, 'Saved home address');

      final home = Orders.fromJson(orderJson(method: 'home_delivery'));
      expect(home.pharmacyBranch, isNull);
      expect(home.deliveryAddress, 'Saved home address');

      final missingBranch = Orders.fromJson({
        ...orderJson(),
        'pharmacy_branch': null,
        'pharmacy_branch_id': null,
      });
      expect(missingBranch.deliveryMethod, DeliveryMethod.pharmacy_pickup);
      expect(missingBranch.branchName, isNull);
      expect(missingBranch.deliveryAddress, isNull);

      final invalid = Orders.fromJson({
        ...orderJson(),
        'pharmacy_branch': {
          'id': 7,
          'title': 'Pickup branch',
          'address': 'Branch street',
          'lat': 'north',
          'lng': 200,
        },
      });
      expect(invalid.pharmacyBranch?.latitude, isNull);
      expect(invalid.pharmacyBranch?.hasValidCoordinates, isFalse);

      final unknown = Orders.fromJson(orderJson(method: 'courier'));
      expect(unknown.deliveryMethod, isNull);
      expect(unknown.deliveryAddress, isNull);

      final malformed = Orders.fromJson({
        'id': 1,
        'delivery_way': 'pharmacy_pickup',
        'pharmacy_branch': 'x',
        'address': 'Saved home address',
      });
      expect(malformed.pharmacyBranch, isNull);
      expect(malformed.deliveryMethod, DeliveryMethod.pharmacy_pickup);
      expect(malformed.deliveryAddress, isNull);
    },
  );

  testWidgets(
    'pickup survives loading and places the selected branch without shipping address',
    (tester) async {
      CommonCaching.address = MyAddress(
        id: 3,
        address: 'Saved home address',
        city: const GenericModel(id: 1, title: 'Cairo', shippingPrice: 61),
      );
      await tester.runAsync(
        () => cart.addToCart(
          CartItem(
            productId: 10,
            qty: 1,
            stock: 5,
            price: 244.5,
            currentItemPrice: 244.5,
            productModel: ProductModel(id: 10, title: 'Medicine'),
          ),
        ),
      );
      await pump(tester, const CartBody());
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text(S.current.pharmacyPickup),
        250,
        scrollable: scrollable,
      );
      await tester.tap(find.text(S.current.pharmacyPickup));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CartLocationDesign>(find.byType(CartLocationDesign))
            .deliveryMethod,
        DeliveryMethod.pharmacy_pickup,
      );
      // Refresh removes and recreates the delivery selector while keeping CartBody.
      await tester.runAsync(() => cart.getCartData());
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CartLocationDesign>(find.byType(CartLocationDesign))
            .deliveryMethod,
        DeliveryMethod.pharmacy_pickup,
      );
      final pickup = tester
          .widgetList<DeliveryOption>(find.byType(DeliveryOption))
          .singleWhere((option) => option.label == S.current.pharmacyPickup);
      expect(pickup.isSelected, isTrue);
      await tester.scrollUntilVisible(
        find.text(S.current.placeOrder),
        250,
        scrollable: scrollable,
      );
      await tester.tap(find.text(S.current.placeOrder));
      await tester.pump();
      expect(remote.requests, hasLength(1));
      expect(
        remote.requests.single.deliveryMethod,
        DeliveryMethod.pharmacy_pickup,
      );
      expect(remote.requests.single.addressId, isNull);
      expect(remote.requests.single.pharmacyBranchId, 7);
      await tester.runAsync(() async {
        remote.response.complete(Orders.fromJson(orderJson()));
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pumpAndSettle();
      expect(find.byType(OrderSuccessDialog), findsOneWidget);
      expect(find.text('Branch street'), findsOneWidget);
      expect(find.text('Saved home address'), findsNothing);
      expect(
        tester
            .widget<OrderSuccessDialog>(find.byType(OrderSuccessDialog))
            .order
            .total,
        244.5,
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final locale in ['en', 'ar']) {
    testWidgets('created pickup order details are correct in $locale', (
      tester,
    ) async {
      await pump(
        tester,
        OrderDetailsPage(order: Orders.fromJson(orderJson())),
        locale: locale,
      );
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Pickup branch'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('Branch street'), findsOneWidget);
      expect(find.text(S.current.homeDelivery), findsNothing);
      expect(find.text('Saved home address'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('ABILIFY'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('220.5'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('244.5'),
        200,
        scrollable: scrollable,
      );
      expect(find.text('244.5'), findsOneWidget);
      expect(find.text(S.current.freeDeleivery), findsOneWidget);
      expect(find.text('61 ${S.current.egp}'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'delivery receipt retains server shipping and home address in $locale',
      (tester) async {
        await pump(
          tester,
          SingleChildScrollView(
            child: OrderReceipt(
              order: Orders.fromJson(orderJson(method: 'home_delivery')),
            ),
          ),
          locale: locale,
        );
        expect(find.text(S.current.homeDelivery), findsOneWidget);
        expect(find.text('305.5 ${S.current.egp}'), findsOneWidget);
        expect(find.text('61 ${S.current.egp}'), findsOneWidget);
        expect(find.text('Saved home address'), findsOneWidget);
        expect(find.text('Pickup branch'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('home delivery details keep the customer address in $locale', (
      tester,
    ) async {
      await pump(
        tester,
        OrderDetailsInfo(
          orders: Orders.fromJson(orderJson(method: 'home_delivery')),
        ),
        locale: locale,
      );
      expect(find.text(S.current.homeDelivery), findsOneWidget);
      expect(find.text(S.current.address), findsOneWidget);
      expect(find.text('Saved home address'), findsOneWidget);
      expect(find.text('Pickup branch'), findsNothing);
      expect(
        find.byKey(const ValueKey('order-branch-directions')),
        findsNothing,
      );
      if (locale == 'ar') {
        expect(
          Directionality.of(tester.element(find.byType(OrderDetailsInfo))),
          TextDirection.rtl,
        );
      }
      expect(tester.takeException(), isNull);
    });
    testWidgets('pickup details show the branch and directions in $locale', (
      tester,
    ) async {
      await pump(
        tester,
        OrderDetailsInfo(orders: Orders.fromJson(orderJson())),
        locale: locale,
      );
      expect(find.text(S.current.pharmacyPickup), findsWidgets);
      expect(find.text(S.current.pharmacyAddress), findsOneWidget);
      expect(find.text('Pickup branch'), findsOneWidget);
      expect(find.text('Branch street'), findsOneWidget);
      expect(find.text(S.current.homeDelivery), findsNothing);
      expect(find.text('Saved home address'), findsNothing);
      expect(find.text(S.current.trackOnMap), findsOneWidget);
      expect(
        find.byKey(const ValueKey('order-branch-directions')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'missing branch data and invalid coordinates stay hidden in $locale',
      (tester) async {
        await pump(
          tester,
          OrderDetailsInfo(
            orders: Orders.fromJson({
              ...orderJson(),
              'pharmacy_branch': null,
              'pharmacy_branch_id': null,
            }),
          ),
          locale: locale,
        );
        expect(find.text(S.current.pharmacyPickup), findsOneWidget);
        expect(find.text('Saved home address'), findsNothing);
        expect(
          find.byKey(const ValueKey('order-branch-directions')),
          findsNothing,
        );
        await pump(
          tester,
          OrderDetailsInfo(
            orders: Orders.fromJson({
              ...orderJson(),
              'pharmacy_branch': {
                'id': 7,
                'title': 'Pickup branch',
                'address': 'Branch street',
                'lat': 91,
                'lng': 31.2,
              },
            }),
          ),
          locale: locale,
        );
        expect(find.text('Pickup branch'), findsOneWidget);
        expect(find.text('Branch street'), findsOneWidget);
        expect(find.text('Saved home address'), findsNothing);
        expect(
          find.byKey(const ValueKey('order-branch-directions')),
          findsNothing,
        );
        await pump(
          tester,
          OrderDetailsInfo(
            orders: Orders.fromJson(orderJson(method: 'courier')),
          ),
          locale: locale,
        );
        expect(find.text(S.current.homeDelivery), findsNothing);
        expect(find.text(S.current.pharmacyPickup), findsNothing);
        expect(find.text('Saved home address'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
