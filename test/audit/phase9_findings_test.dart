// Audit-only characterization tests: assertions document current defects.
// A passing test here demonstrates a finding, not production readiness.
import 'dart:async';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/models/request/promotion_order_params.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/checkout/checkout_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/checkout/checkout_state_data.dart';
import 'package:bond/features/orders/presentation/cubit/quote/quote_cubit.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/api_test_client.dart';
import '../features/orders/quote_cubit_test.dart'
    show QuoteTestRepository, QuoteTestRemote, quoteProduct, quoteFixture;
import '../features/orders/promotion_checkout_test.dart'
    show CheckoutTestRepository, createdOrder;

class FailedCleanupRepository extends CheckoutTestRepository {
  FailedCleanupRepository(super.local, super.remote);
  @override
  Future<Either<Failure, bool>> clearBundleCart() async => const Left(
    ServerFailure(error: 'Simulated local storage failure', code: 0),
  );
}

class ForwardingRepository extends QuoteTestRepository {
  final OrderRepositoryImpl orders;
  ForwardingRepository(super.local, super.remote, this.orders);
  @override
  Future<Either<Failure, Orders>> placePromotionOrder({
    required PromotionOrderParams params,
  }) => orders.placePromotionOrder(params: params);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeApiTests);
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    ApiConfig.userToken = 'audit-account-a';
    ApiConfig.isGuest = false;
    ApiConfig.language = Language.english;
  });
  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 1));
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
    }
  }

  test(
    'F05: normal logout preference clearing removes uncertain-order protection',
    () async {
      final repository = CheckoutTestRepository(
        OrderLocaleDataSourceImpl(sharedPreferences: prefs),
        QuoteTestRemote(),
      );
      await prefs.setBool(CheckoutCubit.pendingKey, true);
      final checkout = CheckoutCubit(repository, prefs);
      expect(checkout.state.data!.phase, CheckoutPhase.uncertain);
      // Matches AuthRemoteDataSourceImpl.logOut local cleanup; no logout HTTP call.
      await prefs.clear();
      await ApiConfig().init();
      expect(checkout.state.data!.phase, CheckoutPhase.idle);
      expect(prefs.containsKey(CheckoutCubit.pendingKey), isFalse);
      await checkout.close();
    },
  );

  test(
    'F06: queued standalone product addition survives a session switch and rewrites cleared storage',
    () async {
      final repository = QuoteTestRepository(
        OrderLocaleDataSourceImpl(sharedPreferences: prefs),
        QuoteTestRemote(),
      );
      final cart = CartCubit(repository, prefs);
      final addition = cart.addToCart(quoteProduct());
      // The queued product mutation has not run yet; this mirrors local logout cleanup.
      final clear = prefs.clear();
      ApiConfig.userToken = null;
      ApiConfig.isGuest = true;
      await clear;
      await addition;
      expect(prefs.getStringList('cartList'), hasLength(1));
      expect(cart.cartList.single.productId, 1);
      await cart.close();
    },
  );

  test('F10: legacy production placement has no duplicate-call lock', () async {
    final remote = QuoteTestRemote();
    final repository = QuoteTestRepository(
      OrderLocaleDataSourceImpl(sharedPreferences: prefs),
      remote,
    );
    final cart = CartCubit(repository, prefs);
    try {
      await cart.addToCart(quoteProduct());
      await cart.getCartData();
      final params = CartParams(items: cart.cartList);
      await Future.wait([
        cart.placeOrder(cart: params),
        cart.placeOrder(cart: params),
      ]);
      expect(remote.orders, 2);
    } finally {
      await cart.close();
    }
  });

  test(
    'F09: a successful null product envelope is parsed as an empty product',
    () async {
      final client = ApiTestClient();
      try {
        client.body = {'ok': true, 'code': 200, 'data': null};
        final product = await ProductRemoteDataSourceImpl(
          dioConsumer: client.consumer,
        ).getProductDetails(1);
        expect(product.id, isNull);
        expect(product.salePrice, isNull);
      } finally {
        client.dispose();
      }
    },
  );

  testWidgets(
    'F04: successful cash order drops recovery marker despite failed bundle cleanup',
    (tester) async {
      late FailedCleanupRepository repository;
      late CartCubit cart;
      late QuoteCubit quote;
      await tester.runAsync(() async {
        repository = FailedCleanupRepository(
          OrderLocaleDataSourceImpl(sharedPreferences: prefs),
          QuoteTestRemote(),
        );
        cart = CartCubit(repository, prefs);
        cart.beginQuotePreview();
        quote = QuoteCubit(repository);
        await cart.addBundle(
          BundleModel(id: 8, title: 'Audit bundle', price: 220),
        );
        await cart.getCartData();
      });
      try {
        quote.bind(cart);
        quote.setContext(addressId: 1);
        await tester.pump(const Duration(milliseconds: 500));
        repository.responses.single.complete(Right(quoteFixture()));
        await tester.pump();
        expect(quote.isCurrent, isTrue);
        final placement = cart.checkout.submit(
          cart: cart,
          quote: quote,
          addressId: 1,
          delivery: DeliveryMethod.home_delivery,
          payment: PaymentType.cash,
        );
        await drain(tester);
        repository.orderResults.single.complete(Right(createdOrder()));
        await drain(tester);
        await placement;
        expect(cart.checkout.state.data!.phase, CheckoutPhase.success);
        expect(cart.checkout.state.data!.cartCleared, isFalse);
        expect(prefs.containsKey(CheckoutCubit.pendingKey), isFalse);
        expect(
          prefs.getStringList(OrderLocaleDataSourceImpl.bundleCartKey),
          hasLength(1),
        );
        late CartCubit restored;
        await tester.runAsync(() async {
          restored = CartCubit(repository, prefs);
          await restored.restoreBundles();
        });
        expect(restored.bundleCartList.single.promotionId, 8);
        await tester.runAsync(restored.close);
      } finally {
        await tester.runAsync(() async {
          await quote.close();
          await cart.close();
        });
      }
    },
  );

  testWidgets(
    'F03: session switch before transport interceptor sends frozen order using the new account token',
    (tester) async {
      late ApiTestClient client;
      late ForwardingRepository repository;
      late CartCubit cart;
      late QuoteCubit quote;
      final entered = Completer<void>();
      final releaseTransport = Completer<void>();
      await tester.runAsync(() async {
        client = ApiTestClient();
        ApiConfig.userToken = 'audit-account-a';
        client.body = {
          'data': {
            'id': 13,
            'order_number': 'AUDIT-ONLY',
            'status': 'pending',
            'payment_method': 'cash',
            'payment_status': 'unpaid',
            'total': 598,
          },
        };
        client.dio.interceptors.insert(
          0,
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              entered.complete();
              await releaseTransport.future;
              handler.next(options);
            },
          ),
        );
        final local = OrderLocaleDataSourceImpl(sharedPreferences: prefs);
        final real = OrderRepositoryImpl(
          orderRemoteDataSource: OrderRemoteDataSourceImpl(
            dioConsumer: client.consumer,
          ),
          orderLocaleDataSource: local,
        );
        repository = ForwardingRepository(local, QuoteTestRemote(), real);
        cart = CartCubit(repository, prefs);
        cart.beginQuotePreview();
        quote = QuoteCubit(repository);
        await cart.addToCart(quoteProduct());
        await cart.getCartData();
      });
      try {
        quote.bind(cart);
        quote.setContext(addressId: 1);
        await tester.pump(const Duration(milliseconds: 500));
        repository.responses.single.complete(Right(quoteFixture()));
        await tester.pump();
        expect(quote.isCurrent, isTrue);
        final placement = cart.checkout.submit(
          cart: cart,
          quote: quote,
          addressId: 1,
          delivery: DeliveryMethod.home_delivery,
          payment: PaymentType.cash,
        );
        await drain(tester);
        expect(
          entered.isCompleted,
          isTrue,
          reason:
              '${cart.checkout.state.data!.phase} ${cart.checkout.state.data!.failure?.message}',
        );
        ApiConfig.userToken = 'audit-account-b';
        ApiConfig.changes.value++;
        releaseTransport.complete();
        await drain(tester);
        await placement;
        expect(
          client.requests.single.headers['Authorization'],
          'Bearer audit-account-b',
        );
        expect((client.requests.single.data as Map)['address_id'], 1);
        expect(cart.checkout.state.data!.phase, CheckoutPhase.uncertain);
        expect(
          cart.cartList,
          hasLength(1),
        ); // Response isolation works; transport isolation failed.
      } finally {
        await tester.runAsync(() async {
          await quote.close();
          await cart.close();
        });
        client.dispose();
      }
    },
  );
}
