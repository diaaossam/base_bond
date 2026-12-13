import 'dart:async';

import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/enum/order_type.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/order_details_cubit.dart';
import 'package:bond/features/orders/presentation/pages/order_details_page.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/api_test_client.dart';

class _Remote implements OrderRemoteDataSource {
  final ids = <int>[];
  final calls = <Completer<Orders>>[];
  Object? failure;

  @override
  Future<Orders> getOrderDetails({required int id}) {
    ids.add(id);
    if (failure != null) return Future.error(failure!);
    final call = Completer<Orders>();
    calls.add(call);
    return call.future;
  }

  @override
  Future<String> deleteOrder({required num id}) async => 'Canceled';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> detailsJson({
  required int id,
  String method = 'pharmacy_pickup',
  String title = 'Latest medicine',
  String branchTitle = 'Pickup branch',
  bool includeBranch = true,
  String status = 'pending',
  num total = 244.5,
}) => {
  'id': id,
  'order_number': 'ORD-$id',
  'status': status,
  'delivery_way': method,
  'address': 'Saved home address',
  'address_data': {'id': 3, 'address': 'Saved home address'},
  'pharmacy_branch_id': includeBranch ? 7 : null,
  'pharmacy_branch': includeBranch
      ? {
          'id': 7,
          'title': branchTitle,
          'address': 'Branch street',
          'lat': 30.1,
          'lng': 31.2,
        }
      : null,
  'payment_method': 'cash',
  'subtotal': total,
  'shipping_price': method == 'pharmacy_pickup' ? 0 : 61,
  'total': total,
  'items': [
    {
      'id': 1,
      'product': {'id': 10, 'title': title},
      'quantity': 1,
      'unit_price': total,
      'total_price': total,
    },
  ],
};

Orders seeded(int id) => Orders.fromJson(
  detailsJson(
    id: id,
    method: 'home_delivery',
    title: 'Saved medicine',
    includeBranch: false,
    total: 10,
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeApiTests);

  test('GET /orders/{id} keeps delivery, branch, and payment fields', () async {
    final client = ApiTestClient();
    addTearDown(client.dispose);
    client.body = {'data': detailsJson(id: 42, title: 'ABIMOL')};
    final source = OrderRemoteDataSourceImpl(dioConsumer: client.consumer);
    final order = await source.getOrderDetails(id: 42);
    final request = client.requests.single;
    expect(request.method, 'GET');
    expect(request.uri.path, endsWith('/orders/42'));
    expect(request.headers['Authorization'], 'Bearer test-token');
    expect(request.headers['Accept-Language'], 'en');
    expect(order.deliveryMethod, DeliveryMethod.pharmacy_pickup);
    expect(order.pharmacyBranch?.id, 7);
    expect(order.branchName, 'Pickup branch');
    expect(order.branchAddress, 'Branch street');
    expect(order.pharmacyBranch?.hasValidCoordinates, isTrue);
    expect(order.paymentMethod, 'cash');
    expect(order.total, 244.5);
    expect(order.items?.single.product?.title, 'ABIMOL');

    client.requests.clear();
    client.body = {'data': detailsJson(id: 42, includeBranch: false)};
    final missing = await source.getOrderDetails(id: 42);
    expect(missing.deliveryMethod, DeliveryMethod.pharmacy_pickup);
    expect(missing.pharmacyBranch, isNull);
    expect(missing.deliveryAddress, isNull);
    expect(missing.customerAddress, 'Saved home address');
  });

  test(
    'details keep the opened order until a newer response arrives',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final remote = _Remote();
      final repository = OrderRepositoryImpl(
        orderRemoteDataSource: remote,
        orderLocaleDataSource: OrderLocaleDataSourceImpl(
          sharedPreferences: prefs,
        ),
      );
      final cubit = OrderDetailsCubit(repository);
      addTearDown(cubit.close);

      final opened = seeded(1);
      final first = cubit.open(opened);
      final duplicate = cubit.load(id: 1);
      expect(identical(first, duplicate), isTrue);
      expect(remote.ids, [1]);
      expect(cubit.order?.items?.single.product?.title, 'Saved medicine');
      expect(cubit.refreshed, isFalse);
      expect(cubit.state.isLoading, isTrue);

      final second = cubit.open(seeded(2));
      expect(remote.ids, [1, 2]);
      expect(cubit.order?.id, 2);
      expect(cubit.refreshed, isFalse);

      remote.calls[1].complete(
        Orders.fromJson(detailsJson(id: 2, title: 'Latest medicine')),
      );
      await second;
      remote.calls[0].complete(
        Orders.fromJson(detailsJson(id: 1, title: 'Stale medicine')),
      );
      await first;
      expect(cubit.order?.id, 2);
      expect(cubit.order?.items?.single.product?.title, 'Latest medicine');
      expect(cubit.refreshed, isTrue);

      remote.failure = Exception('Unavailable');
      await cubit.load(id: 2, force: true);
      expect(cubit.refreshed, isTrue);
      expect(cubit.order?.items?.single.product?.title, 'Latest medicine');
      expect(cubit.state.error.toString(), contains('Unavailable'));

      remote.failure = null;
      final before = remote.ids.length;
      await cubit.load(id: 2);
      expect(remote.ids.length, before);

      final canceled = cubit.cancelOrder(id: 2);
      await Future<void>.delayed(Duration.zero);
      remote.calls.last.complete(
        Orders.fromJson(
          detailsJson(id: 2, status: 'canceled', title: 'Latest medicine'),
        ),
      );
      await canceled;
      expect(cubit.order?.status, OrderType.canceled);
      expect(remote.ids.length, before + 1);
    },
  );

  testWidgets('the details screen shows saved data, then the refreshed order', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final remote = _Remote();
    final repository = OrderRepositoryImpl(
      orderRemoteDataSource: remote,
      orderLocaleDataSource: OrderLocaleDataSourceImpl(
        sharedPreferences: prefs,
      ),
    );
    await sl.reset();
    sl.registerSingleton<SharedPreferences>(prefs);
    sl.registerFactory<OrderDetailsCubit>(() => OrderDetailsCubit(repository));
    addTearDown(sl.reset);

    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SizeConfig.screenWidth = 390;
    SizeConfig.bodyHeight = 844;

    final host = GlobalKey<_HostState>();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          locale: const Locale('en'),
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: _Host(key: host, order: seeded(8)),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Saved medicine'), findsOneWidget);
    expect(find.text('Saved home address'), findsOneWidget);
    expect(find.text(S.current.orderDetailsSaved), findsOneWidget);
    expect(find.byKey(const ValueKey('order-details-loading')), findsOneWidget);
    expect(find.text('Latest medicine'), findsNothing);
    expect(remote.ids, [8]);

    host.currentState!.show(seeded(9));
    await tester.pump();
    expect(find.text('Saved medicine'), findsOneWidget);
    expect(remote.ids, [8, 9]);
    remote.calls[1].complete(
      Orders.fromJson(
        detailsJson(id: 9, title: 'Next medicine', branchTitle: 'Next branch'),
      ),
    );
    remote.calls[0].complete(
      Orders.fromJson(
        detailsJson(
          id: 8,
          title: 'Stale medicine',
          branchTitle: 'Stale branch',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(S.current.orderDetailsLatest), findsOneWidget);
    expect(find.text('Next branch'), findsOneWidget);
    expect(find.text('Stale branch'), findsNothing);

    host.currentState!.show(seeded(8));
    await tester.pump();
    remote.calls.last.complete(
      Orders.fromJson(
        detailsJson(id: 8, includeBranch: false, title: 'Latest medicine'),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pump();
    expect(find.text(S.current.orderDetailsLatest), findsOneWidget);
    expect(find.text(S.current.pharmacyPickup), findsOneWidget);
    expect(find.text('Saved home address'), findsNothing);
    expect(find.byKey(const ValueKey('order-branch-directions')), findsNothing);

    remote.failure = Exception('Unavailable');
    await tester.widget<RefreshIndicator>(find.byType(RefreshIndicator)).onRefresh();
    await tester.pump();
    expect(find.textContaining('Unavailable'), findsOneWidget);
    expect(find.text(S.current.pharmacyPickup), findsOneWidget);
    expect(find.text('Saved home address'), findsNothing);
    expect(find.byKey(const ValueKey('order-details-retry')), findsOneWidget);

    remote.failure = null;
    await tester.tap(find.byKey(const ValueKey('order-details-retry')));
    await tester.pump();
    remote.calls.last.complete(
      Orders.fromJson(
        detailsJson(
          id: 8,
          title: 'Retried medicine',
          branchTitle: 'Retried branch',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Retried branch'), findsOneWidget);
    expect(find.text('Branch street'), findsOneWidget);
    expect(find.text(S.current.trackOnMap), findsOneWidget);
    expect(find.text('Saved home address'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}

class _Host extends StatefulWidget {
  final Orders order;

  const _Host({super.key, required this.order});

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late Orders order = widget.order;

  void show(Orders next) => setState(() => order = next);

  @override
  Widget build(BuildContext context) => OrderDetailsPage(order: order);
}
