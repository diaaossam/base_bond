import 'dart:async';

import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/request/order_quote_params.dart';
import 'package:bond/features/orders/data/models/response/order_quote_model.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/quote/quote_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/quote/quote_state_data.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/generated/l10n.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/api_test_client.dart';

class QuoteTestRemote extends OrderRemoteDataSource {
  int orders = 0;
  @override
  Future<Orders> placeOrder({required CartParams placeOrderModel}) async {
    orders++;
    return Orders(id: 1);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class QuoteTestRepository extends OrderRepositoryImpl {
  final List<OrderQuoteParams> requests = [];
  final List<Completer<Either<Failure, OrderQuoteModel>>> responses = [];
  int active = 0;
  int maxActive = 0;
  QuoteTestRepository(OrderLocaleDataSource local, QuoteTestRemote remote)
    : super(orderLocaleDataSource: local, orderRemoteDataSource: remote);
  @override
  Future<Either<Failure, OrderQuoteModel>> getOrderQuote({
    required OrderQuoteParams params,
  }) {
    requests.add(params);
    final pending = Completer<Either<Failure, OrderQuoteModel>>();
    responses.add(pending);
    active++;
    if (active > maxActive) maxActive = active;
    return pending.future.whenComplete(() => active--);
  }
}

CartItem quoteProduct({int id = 1}) => CartItem(
  productId: id,
  qty: 1,
  currentItemPrice: 999,
  price: 999,
  stock: 100,
  productModel: ProductModel(
    id: id,
    title: 'Product',
    salePrice: 999,
    images: const [],
  ),
);

OrderQuoteModel quoteFixture({num total = 598, bool? couponValid}) {
  final fixtures = apiFixtures();
  final json = Map<String, dynamic>.from(fixtures['quotes'][0]['data'] as Map);
  json['total'] = total;
  if (couponValid != null) {
    json['coupon'] = {
      'code': 'CODE',
      'valid': couponValid,
      'message': couponValid ? 'Accepted' : 'Not compatible',
      'discount_amount': couponValid ? 10 : 0,
    };
  }
  return OrderQuoteModel.fromJson(json);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late QuoteTestRemote remote;
  late QuoteTestRepository repository;
  late CartCubit cart;
  late QuoteCubit quote;
  late VoidCallback releasePreview;

  setUpAll(() async {
    await S.load(const Locale('en'));
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    remote = QuoteTestRemote();
    repository = QuoteTestRepository(
      OrderLocaleDataSourceImpl(sharedPreferences: prefs),
      remote,
    );
    cart = CartCubit(repository, prefs);
    releasePreview = cart.beginQuotePreview();
    quote = QuoteCubit(repository);
    ApiConfig.userToken = 'account-a';
    ApiConfig.isGuest = false;
    ApiConfig.language = Language.english;
  });
  tearDown(() async {
    await quote.close();
    releasePreview();
    await cart.close();
  });

  void quoteTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.runAsync(() => quote.close());
      }
    });
  }

  Future<void> start(
    WidgetTester tester, {
    bool products = true,
    bool bundles = false,
  }) async {
    await tester.runAsync(() async {
      if (products) await cart.addToCart(quoteProduct());
      if (bundles) {
        await cart.addBundle(
          BundleModel(id: 8, title: 'Bundle', price: 123, availableUnits: 100),
        );
      }
      await cart.getCartData();
    });
    quote.bind(cart);
    await tester.pump();
  }

  Future<void> complete(
    WidgetTester tester,
    int index, {
    num total = 598,
    bool? couponValid,
  }) async {
    repository.responses[index].complete(
      Right(quoteFixture(total: total, couponValid: couponValid)),
    );
    await tester.pump();
  }

  void session({String? token, bool guest = false}) {
    ApiConfig.userToken = token;
    ApiConfig.isGuest = guest;
    ApiConfig.changes.value++;
  }

  quoteTest('empty carts never request quotes', (tester) async {
    await start(tester, products: false);
    await tester.pump(const Duration(seconds: 2));
    expect(quote.state.data!.phase, QuotePhase.empty);
    expect(repository.requests, isEmpty);
  });

  quoteTest('guest selections remain local without quote calls', (
    tester,
  ) async {
    ApiConfig.isGuest = true;
    ApiConfig.userToken = null;
    await start(tester, bundles: true);
    await tester.pump(const Duration(seconds: 2));
    expect(quote.state.data!.phase, QuotePhase.guest);
    expect(repository.requests, isEmpty);
    expect(cart.cartList, hasLength(1));
    expect(cart.bundleCartList, hasLength(1));
  });

  for (final selection in ['products', 'bundles', 'mixed']) {
    quoteTest(
      '$selection requests contain only purchasing inputs after 500ms',
      (tester) async {
        await start(
          tester,
          products: selection != 'bundles',
          bundles: selection != 'products',
        );
        await tester.pump(const Duration(milliseconds: 499));
        expect(repository.requests, isEmpty);
        await tester.pump(const Duration(milliseconds: 1));
        final json = repository.requests.single.toJson();
        expect(json.containsKey('items'), selection != 'bundles');
        expect(json.containsKey('bundles'), selection != 'products');
        if (selection != 'bundles') {
          expect(json['items'], [
            {'product_id': 1, 'quantity': 1},
          ]);
        }
        if (selection != 'products') {
          expect(json['bundles'], [
            {'promotion_id': 8, 'quantity': 1},
          ]);
        }
        expect(
          json.keys,
          everyElement(
            isNot(isIn(['price', 'product', 'stock', 'discount_amount'])),
          ),
        );
        await complete(tester, 0);
        expect(quote.isCurrent, isTrue);
        expect(quote.state.data!.quote!.itemsTotal, 535);
        expect(cart.amount, selection == 'bundles' ? 0 : 999);
      },
    );
  }

  quoteTest('rapid cart changes restart debounce and coalesce pending input', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(
      () => cart.setQuantity(productId: '1', isIncrease: true),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(repository.requests, isEmpty);
    await tester.runAsync(
      () => cart.setQuantity(productId: '1', isIncrease: true),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests.single.items.single.quantity, 3);
    await tester.runAsync(
      () => cart.setQuantity(productId: '1', isIncrease: true),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(repository.requests, hasLength(1));
    await complete(tester, 0, total: 9999);
    expect(quote.isCurrent, isFalse);
    expect(quote.state.data!.quote, isNull);
    expect(repository.requests, hasLength(2));
    expect(repository.requests.last.items.single.quantity, 4);
    await complete(tester, 1, total: 240);
    expect(quote.state.data!.quote!.total, 240);
    expect(repository.maxActive, 1);
  });

  quoteTest(
    'unchanged restoration and cached price changes do not request again',
    (tester) async {
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await complete(tester, 0);
      await tester.runAsync(() async {
        await cart.getCartData();
        await cart.getCartData();
      });
      await tester.pump(const Duration(seconds: 2));
      expect(repository.requests, hasLength(1));
      expect(quote.isCurrent, isTrue);
    },
  );

  quoteTest('request snapshots stay immutable after later cart mutation', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    final request = repository.requests.single;
    await tester.runAsync(
      () => cart.setQuantity(productId: '1', isIncrease: true),
    );
    await tester.pump();
    expect(request.items.single.quantity, 1);
    expect(() => request.items.clear(), throwsUnsupportedError);
    expect(quote.isCurrent, isFalse);
  });

  quoteTest('stale failures cannot replace the latest pricing state', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    quote.setContext(addressId: 2);
    await tester.pump(const Duration(seconds: 1));
    repository.responses[0].complete(
      const Left(ServerFailure(error: 'Old error', code: 400)),
    );
    await tester.pump();
    expect(quote.state.data!.failure, isNull);
    expect(repository.requests.last.addressId, 2);
    await complete(tester, 1);
    expect(quote.isCurrent, isTrue);
  });

  quoteTest('previous quote remains visibly stale until replacement arrives', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await complete(tester, 0, total: 240);
    quote.setContext(addressId: 2);
    expect(quote.isCurrent, isFalse);
    expect(quote.state.data!.isStale, isTrue);
    expect(quote.state.data!.quote!.total, 240);
    await tester.pump(const Duration(seconds: 1));
    await complete(tester, 1, total: 260.25);
    expect(quote.isCurrent, isTrue);
    expect(quote.state.data!.quote!.total, 260.25);
  });

  for (final valid in [true, false]) {
    quoteTest(
      'coupon valid=$valid is a successful quote, not a local discount',
      (tester) async {
        await start(tester);
        cart.setQuoteCouponCode('CODE');
        await tester.pump(const Duration(milliseconds: 500));
        expect(repository.requests.single.couponCode, 'CODE');
        await complete(tester, 0, couponValid: valid);
        expect(quote.isCurrent, isTrue);
        expect(quote.state.data!.quote!.coupon!.valid, valid);
        expect(cart.couponDiscount, 0);
        await tester.runAsync(
          () => cart.setQuantity(productId: '1', isIncrease: true),
        );
        await tester.pump();
        expect(cart.couponCode, 'CODE');
        expect(quote.isCurrent, isFalse);
        cart.deleteCoupon();
        await tester.pump(const Duration(seconds: 1));
        expect(repository.requests.last.couponCode, isNull);
        expect(prefs.containsKey('coupon'), isFalse);
      },
    );
  }

  quoteTest('restored coupon amount is never authoritative in preview', (
    tester,
  ) async {
    await tester.runAsync(
      () => prefs.setString(
        'coupon',
        '{"couponCode":"RESTORED","discount_amount":900}',
      ),
    );
    await start(tester, products: false, bundles: true);
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests.single.couponCode, 'RESTORED');
    expect(cart.couponDiscount, 0);
  });

  quoteTest('address changes reprice and pickup is explicitly unsupported', (
    tester,
  ) async {
    await start(tester);
    quote.setContext(addressId: 12);
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests.single.addressId, 12);
    quote.setContext(
      addressId: 12,
      deliveryMethod: DeliveryMethod.pharmacy_pickup,
    );
    expect(quote.state.data!.phase, QuotePhase.unsupported);
    await complete(tester, 0);
    expect(quote.state.data!.quote, isNull);
    await tester.pump(const Duration(seconds: 2));
    expect(repository.requests, hasLength(1));
    quote.setContext(addressId: 12);
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests, hasLength(2));
  });

  quoteTest(
    'logout clears pricing immediately and ignores old-session responses',
    (tester) async {
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      session(guest: true);
      expect(quote.state.data!.phase, QuotePhase.guest);
      await complete(tester, 0, total: 9000);
      expect(quote.state.data!.quote, isNull);
      await tester.pump(const Duration(minutes: 1));
      expect(repository.requests, hasLength(1));
      expect(cart.cartList, hasLength(1));
    },
  );

  quoteTest(
    'login after guest and account switches request fresh session pricing',
    (tester) async {
      ApiConfig.isGuest = true;
      ApiConfig.userToken = null;
      await start(tester);
      session(token: 'account-a');
      await tester.pump(const Duration(milliseconds: 500));
      await complete(tester, 0, total: 100);
      session(token: 'account-b');
      expect(quote.state.data!.quote, isNull);
      await tester.pump(const Duration(seconds: 1));
      await complete(tester, 1, total: 200);
      expect(quote.state.data!.quote!.total, 200);
      expect(quote.isCurrent, isTrue);
    },
  );

  quoteTest(
    'session changes during an active request keep one active request',
    (tester) async {
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      session(token: 'account-b');
      await tester.pump(const Duration(seconds: 1));
      expect(repository.requests, hasLength(1));
      await complete(tester, 0, total: 9000);
      expect(quote.state.data!.quote, isNull);
      expect(repository.requests, hasLength(2));
      await complete(tester, 1, total: 100);
      expect(repository.maxActive, 1);
      expect(quote.state.data!.quote!.total, 100);
    },
  );

  quoteTest('API language is part of quote identity', (tester) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await complete(tester, 0);
    ApiConfig.language = Language.arabic;
    ApiConfig.changes.value++;
    expect(quote.isCurrent, isFalse);
    await tester.pump(const Duration(seconds: 1));
    expect(repository.requests, hasLength(2));
    await complete(tester, 1);
    ApiConfig.language =
        Language.kurdishSorani; // Same normalized API language.
    ApiConfig.changes.value++;
    await tester.pump(const Duration(seconds: 2));
    expect(repository.requests, hasLength(2));
  });

  quoteTest(
    '429 respects cooldown and retries only the latest pending snapshot',
    (tester) async {
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      repository.responses.single.complete(
        const Left(
          ServerFailure(
            error: 'Slow down',
            code: 429,
            retryAfter: Duration(seconds: 3),
            rateLimitExceeded: true,
          ),
        ),
      );
      await tester.pump();
      expect(quote.state.data!.phase, QuotePhase.rateLimited);
      quote.setContext(addressId: 7);
      quote.retry(); // Cannot bypass cooldown.
      await tester.pump(const Duration(seconds: 2));
      expect(repository.requests, hasLength(1));
      await tester.pump(const Duration(seconds: 1));
      expect(repository.requests, hasLength(2));
      expect(repository.requests.last.addressId, 7);
      await complete(tester, 1);
      expect(quote.isCurrent, isTrue);
    },
  );

  quoteTest('repeated 429 does not create an automatic retry loop', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    const limited = ServerFailure(
      error: 'Slow down',
      code: 429,
      retryAfter: Duration(seconds: 2),
    );
    repository.responses[0].complete(const Left(limited));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    repository.responses[1].complete(const Left(limited));
    await tester.pump();
    await tester.pump(const Duration(minutes: 1));
    expect(repository.requests, hasLength(2));
    expect(quote.state.data!.phase, QuotePhase.failure);
    quote.retry();
    expect(repository.requests, hasLength(3));
  });

  for (final code in [0, 400, 401, 404, 422]) {
    quoteTest('failure $code stays local and preserves cart selections', (
      tester,
    ) async {
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      repository.responses.single.complete(
        Left(
          ServerFailure(
            error: 'Backend error',
            code: code,
            domainCode: 'example',
            validationErrors: const {
              'quantity': ['Invalid'],
            },
          ),
        ),
      );
      await tester.pump();
      expect(quote.state.data!.phase, QuotePhase.failure);
      expect(quote.state.data!.failure!.domainCode, 'example');
      expect(cart.cartList, hasLength(1));
      await tester.pump(const Duration(seconds: 2));
      expect(repository.requests, hasLength(1));
      if (code != 401) {
        quote.retry();
        expect(repository.requests, hasLength(2));
        await complete(tester, 1);
        expect(quote.isCurrent, isTrue);
      } else {
        quote.setContext(addressId: 2);
        quote.retry();
        await tester.pump(const Duration(seconds: 2));
        expect(repository.requests, hasLength(1));
      }
    });
  }

  for (final total in [0, 598, 598.75]) {
    quoteTest('backend total $total remains unchanged', (tester) async {
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await complete(tester, 0, total: total);
      expect(quote.state.data!.quote!.total, total);
      expect(quote.isCurrent, isTrue);
    });
  }

  quoteTest(
    'line association distinguishes loose products and bundle components',
    (tester) async {
      await start(tester, bundles: true);
      await tester.pump(const Duration(milliseconds: 500));
      await complete(tester, 0);
      final data = quote.state.data!;
      expect(data.productLines(1).single.totalPrice, 240);
      expect(data.bundleLines(8).first.productId, 1);
      expect(data.bundleLines(8).first.totalPrice, 94.29);
      expect(data.bundleLines(8), hasLength(2));
      expect(data.productLines(2), isEmpty);
    },
  );

  quoteTest('leaving and returning to cart invalidates and refreshes prices', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await complete(tester, 0);
    quote.setActive(false);
    expect(quote.isCurrent, isFalse);
    await tester.pump(const Duration(minutes: 1));
    expect(repository.requests, hasLength(1));
    quote.setActive(true);
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests, hasLength(2));
  });

  quoteTest(
    'removing the last selection invalidates in-flight pricing without empty requests',
    (tester) async {
      await start(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(() => cart.deleteItemFromCart(id: '1'));
      await tester.pump();
      expect(quote.state.data!.phase, QuotePhase.empty);
      await complete(tester, 0);
      await tester.pump(const Duration(seconds: 2));
      expect(quote.state.data!.quote, isNull);
      expect(repository.requests, hasLength(1));
    },
  );

  quoteTest('bundle quantity and removal refresh separate bundle selections', (
    tester,
  ) async {
    await start(tester, bundles: true);
    await tester.pump(const Duration(milliseconds: 500));
    await complete(tester, 0);
    await tester.runAsync(
      () => cart.setBundleQuantity(promotionId: 8, isIncrease: true),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(repository.requests.last.bundles.single.quantity, 2);
    expect(repository.requests.last.items.single.quantity, 1);
    await complete(tester, 1);
    await tester.runAsync(() => cart.removeBundle(promotionId: 8));
    await tester.pump(const Duration(seconds: 1));
    expect(repository.requests.last.bundles, isEmpty);
    expect(repository.requests.last.items.single.productId, 1);
  });

  quoteTest('429 without metadata waits a full minute before one retry', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    repository.responses.single.complete(
      const Left(ServerFailure(error: 'Slow down', code: 429)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 59));
    expect(repository.requests, hasLength(1));
    await tester.pump(const Duration(seconds: 1));
    expect(repository.requests, hasLength(2));
  });

  quoteTest('manual retries respect one-second request spacing', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    repository.responses.single.complete(
      const Left(ServerFailure(error: 'Offline', code: 0)),
    );
    await tester.pump();
    quote.retry();
    quote.retry();
    await tester.pump(const Duration(milliseconds: 999));
    expect(repository.requests, hasLength(1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(repository.requests, hasLength(2));
    expect(repository.maxActive, 1);
  });

  quoteTest('closing cancels all timers, listeners and late responses', (
    tester,
  ) async {
    await start(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.runAsync(() => quote.close());
    repository.responses.single.complete(Right(quoteFixture()));
    ApiConfig.changes.value++;
    await tester.pump(const Duration(minutes: 2));
    expect(repository.requests, hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
