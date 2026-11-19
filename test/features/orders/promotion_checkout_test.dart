import 'dart:async';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/enum/order_type.dart';
import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/features/orders/data/models/response/order_quote_model.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/models/request/promotion_order_params.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/checkout/checkout_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/checkout/checkout_state_data.dart';
import 'package:bond/features/orders/presentation/cubit/quote/quote_cubit.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'quote_cubit_test.dart'
    show QuoteTestRepository, QuoteTestRemote, quoteProduct, quoteFixture;

class CheckoutTestRepository extends QuoteTestRepository {
  final List<PromotionOrderParams> orders = [];
  final List<Completer<Either<Failure, Orders>>> orderResults = [];
  CheckoutTestRepository(super.local, super.remote);
  @override
  Future<Either<Failure, Orders>> placePromotionOrder({
    required PromotionOrderParams params,
  }) {
    orders.add(params);
    final completer = Completer<Either<Failure, Orders>>();
    orderResults.add(completer);
    return completer.future;
  }
}

Orders createdOrder({
  num total = 598,
  String method = 'cash',
  String? url,
  String status = 'unpaid',
}) => Orders(
  id: 13,
  orderNumber: 'ORD-13',
  status: OrderType.pending,
  paymentMethod: method,
  paymentStatus: status,
  total: total,
  checkoutUrl: url,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late CheckoutTestRepository repository;
  late CartCubit cart;
  late QuoteCubit quote;
  late CheckoutCubit checkout;
  late VoidCallback release;
  Future<void>? operation;
  setUpAll(() async {
    await S.load(const Locale('en'));
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    ApiConfig.userToken = 'account-a';
    ApiConfig.isGuest = false;
    ApiConfig.language = Language.english;
    repository = CheckoutTestRepository(
      OrderLocaleDataSourceImpl(sharedPreferences: prefs),
      QuoteTestRemote(),
    );
    cart = CartCubit(repository, prefs);
    release = cart.beginQuotePreview();
    quote = QuoteCubit(repository);
    checkout = cart.checkout;
    operation = null;
  });
  tearDown(() async {
    release();
    await quote.close();
    await cart.close();
  });
  void checkoutTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.runAsync(() async {
          await quote.close();
          await checkout.close();
        });
      }
    });
  }

  Future<void> ready(
    WidgetTester tester, {
    bool products = true,
    bool bundles = false,
    String? coupon,
    bool? valid,
    num total = 598.75,
  }) async {
    await tester.runAsync(() async {
      if (products) await cart.addToCart(quoteProduct());
      if (bundles) {
        await cart.addBundle(
          BundleModel(id: 8, title: 'Bundle', availableUnits: 10, price: 220),
        );
      }
      await cart.getCartData();
    });
    if (coupon != null) cart.setQuoteCouponCode(coupon);
    quote.bind(cart);
    quote.setContext(addressId: 1);
    await tester.pump(const Duration(milliseconds: 500));
    repository.responses.single.complete(
      Right(quoteFixture(total: total, couponValid: valid)),
    );
    await tester.pump();
  }

  bool allowed({
    num? address = 1,
    DeliveryMethod delivery = DeliveryMethod.home_delivery,
  }) => checkout.canSubmit(
    cart: cart,
    quote: quote,
    addressId: address,
    delivery: delivery,
  );
  Future<void> dispatch(
    WidgetTester tester, {
    num? address = 1,
    PaymentType payment = PaymentType.cash,
  }) async {
    operation = checkout.submit(
      cart: cart,
      quote: quote,
      addressId: address,
      delivery: DeliveryMethod.home_delivery,
      payment: payment,
      notes: ' customer note ',
    );
    await tester.pump();
  }

  Future<void> finish(
    WidgetTester tester,
    Either<Failure, Orders> result,
  ) async {
    repository.orderResults.last.complete(result);
    for (var i = 0; i < 5; i++) {
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(Duration.zero);
      });
    }
    await operation;
    await tester.pump();
  }

  for (final mode in ['products', 'bundles', 'mixed']) {
    checkoutTest(
      '$mode orders use exact items_total and minimal independent lines',
      (tester) async {
        await ready(
          tester,
          products: mode != 'bundles',
          bundles: mode != 'products',
        );
        expect(allowed(), isTrue);
        await dispatch(tester);
        final json = repository.orders.single.toJson();
        expect(json['expected_items_total'], 535);
        expect(json['expected_items_total'], isNot(598.75));
        expect(json['notes'], 'customer note');
        expect(json.keys, isNot(contains('note')));
        expect(json.keys, isNot(contains('delivery_way')));
        expect(json.containsKey('items'), mode != 'bundles');
        expect(json.containsKey('bundles'), mode != 'products');
        if (mode != 'bundles') {
          expect(json['items'], [
            {'product_id': 1, 'quantity': 1},
          ]);
        }
        if (mode != 'products') {
          expect(json['bundles'], [
            {'promotion_id': 8, 'quantity': 1},
          ]);
        }
        await finish(tester, Right(createdOrder()));
        expect(checkout.state.data!.phase, CheckoutPhase.success);
        expect(cart.isEmpty, isTrue);
        expect(prefs.containsKey(CheckoutCubit.pendingKey), isFalse);
        expect(prefs.containsKey('cartList'), isFalse);
        expect(cart.bundleCartList, isEmpty);
      },
    );
  }

  for (final change in [
    'quantity',
    'address',
    'coupon',
    'session',
    'guest',
    'stale',
    'pickup',
    'addressless',
    'disabled',
  ]) {
    checkoutTest('$change rejects submission before any POST', (tester) async {
      await ready(tester);
      switch (change) {
        case 'quantity':
          await tester.runAsync(
            () => cart.setQuantity(productId: '1', isIncrease: true),
          );
        case 'address':
          quote.setContext(addressId: 2);
        case 'coupon':
          cart.setQuoteCouponCode('NEW');
        case 'session':
          ApiConfig.userToken = 'account-b';
          ApiConfig.changes.value++;
        case 'guest':
          ApiConfig.isGuest = true;
        case 'stale':
          quote.invalidate();
        case 'pickup':
          quote.setContext(
            addressId: 1,
            deliveryMethod: DeliveryMethod.pharmacy_pickup,
          );
        case 'addressless':
          quote.setContext();
        case 'disabled':
          release();
      }
      await dispatch(tester);
      expect(repository.orders, isEmpty);
      expect(cart.cartList, hasLength(1));
    });
  }

  checkoutTest('invalid coupon must be explicitly removed and requoted', (
    tester,
  ) async {
    await ready(tester, coupon: 'CODE', valid: false);
    await dispatch(tester);
    expect(repository.orders, isEmpty);
    cart.deleteCoupon();
    await tester.pump(const Duration(seconds: 1));
    repository.responses.last.complete(Right(quoteFixture()));
    await tester.pump();
    expect(allowed(), isTrue);
    await dispatch(tester);
    expect(repository.orders.single.selections.couponCode, isNull);
  });

  for (final code in ['pricing_changed', 'coupon_not_combinable']) {
    checkoutTest(
      '$code requotes but never resubmits without review and a new tap',
      (tester) async {
        await ready(
          tester,
          coupon: code == 'coupon_not_combinable' ? 'CODE' : null,
          valid: true,
        );
        await dispatch(tester);
        await finish(
          tester,
          Left(
            ServerFailure(
              error: 'Review backend totals',
              code: 400,
              domainCode: code,
            ),
          ),
        );
        expect(checkout.state.data!.phase, CheckoutPhase.reviewRequired);
        expect(cart.cartList, hasLength(1));
        expect(allowed(), isFalse);
        if (code == 'coupon_not_combinable') expect(cart.couponCode, isNull);
        checkout.confirmReview(quote);
        expect(checkout.state.data!.phase, CheckoutPhase.reviewRequired);
        await tester.pump(const Duration(seconds: 1));
        repository.responses.last.complete(Right(quoteFixture(total: 600)));
        await tester.pump();
        expect(repository.orders, hasLength(1));
        expect(allowed(), isFalse);
        checkout.confirmReview(quote);
        expect(allowed(), isTrue);
        expect(repository.orders, hasLength(1));
        await dispatch(tester);
        expect(repository.orders, hasLength(2));
      },
    );
  }

  for (final code in ['bundle_unavailable', 'bundle_not_combinable']) {
    checkoutTest('$code preserves multiple bundles until customer correction', (
      tester,
    ) async {
      await ready(tester, bundles: true);
      await tester.runAsync(
        () => cart.addBundle(BundleModel(id: 9, title: 'Second', price: 10)),
      );
      await tester.pump(const Duration(seconds: 1));
      repository.responses.last.complete(Right(quoteFixture()));
      await tester.pump();
      await dispatch(tester);
      await finish(
        tester,
        Left(
          ServerFailure(error: 'Bundle conflict', code: 400, domainCode: code),
        ),
      );
      expect(cart.bundleCartList.map((b) => b.promotionId), [8, 9]);
      expect(cart.cartList, hasLength(1));
      expect(allowed(), isFalse);
      await tester.runAsync(() => cart.removeBundle(promotionId: 9));
      await tester.pump(const Duration(seconds: 1));
      expect(repository.requests.last.bundles.single.promotionId, 8);
    });
  }

  for (final status in [400, 401, 422, 429]) {
    checkoutTest(
      'HTTP $status preserves cart and requires a new explicit attempt',
      (tester) async {
        await ready(tester);
        await dispatch(tester);
        await finish(
          tester,
          Left(
            ServerFailure(
              error: 'Backend rejection',
              code: status,
              validationErrors: const {
                'items': ['invalid'],
              },
              retryAfter: const Duration(seconds: 2),
            ),
          ),
        );
        expect(cart.cartList, hasLength(1));
        expect(repository.orders, hasLength(1));
        expect(checkout.state.data!.failure!.validationErrors['items'], [
          'invalid',
        ]);
        expect(prefs.containsKey(CheckoutCubit.pendingKey), isFalse);
        if (status == 429) {
          expect(allowed(), isFalse);
          await tester.pump(const Duration(seconds: 2));
        }
        expect(repository.orders, hasLength(1));
      },
    );
  }

  for (final status in [0, 408, 500]) {
    checkoutTest(
      'uncertain transport/server result $status prevents duplicate orders and survives recreation',
      (tester) async {
        await ready(tester);
        await dispatch(tester);
        await finish(
          tester,
          Left(ServerFailure(error: 'Uncertain network result', code: status)),
        );
        expect(checkout.state.data!.phase, CheckoutPhase.uncertain);
        expect(allowed(), isFalse);
        await dispatch(tester);
        expect(repository.orders, hasLength(1));
        final recovered = CheckoutCubit(repository, prefs);
        expect(recovered.state.data!.phase, CheckoutPhase.uncertain);
        await recovered.close();
        expect(cart.cartList, hasLength(1));
      },
    );
  }

  checkoutTest(
    'rapid taps and screen re-entry share the same in-progress attempt',
    (tester) async {
      await ready(tester);
      await dispatch(tester);
      final first = operation;
      await dispatch(tester);
      expect(repository.orders, hasLength(1));
      expect(cart.checkout, same(checkout));
      expect(checkout.state.data!.phase, CheckoutPhase.submitting);
      operation = first;
      await finish(tester, Right(createdOrder()));
      expect(checkout.state.data!.phase, CheckoutPhase.success);
    },
  );

  checkoutTest(
    'newer cart selections are not erased by old successful placement',
    (tester) async {
      await ready(tester);
      await dispatch(tester);
      await tester.runAsync(() => cart.addToCart(quoteProduct(id: 2)));
      await finish(tester, Right(createdOrder()));
      expect(cart.cartList, hasLength(2));
      expect(checkout.state.data!.cartCleared, isFalse);
    },
  );

  checkoutTest(
    'logout during placement hides order identity and never clears another session',
    (tester) async {
      await ready(tester);
      await dispatch(tester);
      ApiConfig.userToken = 'account-b';
      ApiConfig.changes.value++;
      await finish(tester, Right(createdOrder()));
      expect(checkout.state.data!.order, isNull);
      expect(cart.cartList, hasLength(1));
      expect(allowed(), isFalse);
    },
  );

  for (final url in [
    null,
    'not a url',
    'https://payments.example/checkout?success=false',
  ]) {
    checkoutTest(
      'card response URL $url stays unpaid, retains identity and cart, never repeats POST',
      (tester) async {
        await ready(tester);
        await dispatch(tester);
        expect(repository.orders.single.toJson()['payment_method'], 'cash');
        await finish(tester, Right(createdOrder(method: 'card', url: url)));
        expect(checkout.state.data!.phase, CheckoutPhase.paymentRecovery);
        expect(checkout.state.data!.order!.id, 13);
        expect(cart.cartList, hasLength(1));
        await dispatch(tester);
        expect(repository.orders, hasLength(1));
      },
    );
  }

  checkoutTest(
    'zero-total response cash overrides selected card without Paymob',
    (tester) async {
      await ready(tester, total: 0);
      await dispatch(tester, payment: PaymentType.visa);
      await finish(tester, Right(createdOrder(total: 0)));
      expect(checkout.state.data!.phase, CheckoutPhase.success);
      expect(checkout.state.data!.order!.total, 0);
      expect(cart.isEmpty, isTrue);
    },
  );

  checkoutTest(
    'positive card checkout is blocked before POST pending payment verification contract',
    (tester) async {
      await ready(tester);
      await dispatch(tester, payment: PaymentType.visa);
      expect(repository.orders, isEmpty);
      expect(cart.cartList, hasLength(1));
    },
  );

  checkoutTest('malformed successful order remains uncertain without cleanup', (
    tester,
  ) async {
    await ready(tester);
    await dispatch(tester);
    await finish(tester, Right(Orders(id: 13)));
    expect(checkout.state.data!.phase, CheckoutPhase.uncertain);
    expect(cart.cartList, hasLength(1));
  });

  checkoutTest(
    'fractional items_total is sent without rounding or recomputation',
    (tester) async {
      await ready(tester);
      quote.retry();
      await tester.pump(const Duration(seconds: 1));
      final json = quoteFixture().toJson()..['items_total'] = 535.123456789;
      repository.responses.last.complete(Right(OrderQuoteModel.fromJson(json)));
      await tester.pump();
      await dispatch(tester);
      expect(repository.orders.single.expectedItemsTotal, 535.123456789);
    },
  );

  checkoutTest(
    'unresolved preview cannot bypass protection through legacy CartCubit',
    (tester) async {
      await ready(tester);
      await dispatch(tester);
      await finish(
        tester,
        const Left(ServerFailure(error: 'Timeout', code: 0)),
      );
      release();
      await tester.runAsync(
        () => cart.placeOrder(cart: CartParams(items: cart.cartList)),
      );
      expect((repository.orderRemoteDataSource as QuoteTestRemote).orders, 0);
      expect(repository.orders, hasLength(1));
    },
  );

  checkoutTest(
    'closed Quote and direct mutable selection changes are rejected',
    (tester) async {
      await ready(tester);
      cart.cartList.single.qty = 5;
      expect(allowed(), isFalse);
      cart.cartList.single.qty = 1;
      await tester.runAsync(() => quote.close());
      expect(allowed(), isFalse);
    },
  );

  test(
    'checkout URLs require HTTPS, host and no credentials; they are never payment proof',
    () {
      expect(CheckoutCubit.validCheckoutUrl(null), isFalse);
      expect(CheckoutCubit.validCheckoutUrl('http://example.com/pay'), isFalse);
      expect(
        CheckoutCubit.validCheckoutUrl('https://user:pass@example.com/pay'),
        isFalse,
      );
      expect(
        CheckoutCubit.validCheckoutUrl('https://example.com/pay?success=false'),
        isTrue,
      );
    },
  );
  test(
    'old nullable order data and new discount/bundle metadata parse safely',
    () {
      final old = Orders.fromJson({'id': 1, 'status': 'pending', 'total': 100});
      expect(old.promotions, isEmpty);
      expect(old.paidAt, isNull);
      expect(old.paymentStatus, isNull);
      final order = Orders.fromJson({
        'id': 2,
        'status': 'pending',
        'payment_method': 'card',
        'payment_status': 'unpaid',
        'paid_at': null,
        'currency': 'EGP',
        'total': 50.25,
        'coupon_discount_amount': 2,
        'promotion_discount_amount': 10.5,
        'discount_amount': 12.5,
        'promotions': [
          {'id': 8, 'type': 'bundle', 'discount_amount': 10.5},
        ],
        'items': [
          {
            'quantity': 1,
            'unit_price': 60,
            'discount_amount': 10.5,
            'total_price': 49.5,
            'bundle': {'id': 8, 'title': 'Backend bundle'},
          },
        ],
      });
      expect(order.paymentType, PaymentType.visa);
      expect(order.total, 50.25);
      expect(order.items!.single.bundle!.id, 8);
      expect(order.items!.single.discountAmount, 10.5);
      expect(order.promotions.single.id, 8);
    },
  );
}
