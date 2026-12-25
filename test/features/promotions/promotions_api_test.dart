import 'package:bond/config/dependencies/injectable_dependencies.config.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/global_models/pagination_params.dart';
import 'package:bond/core/services/network/error/failures.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/models/request/order_quote_params.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/promotions/data/datasources/promotions_remote_data_source.dart';
import 'package:bond/features/promotions/data/models/request/promotion_params.dart';
import 'package:bond/features/promotions/data/repositories/promotions_repository_impl.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/api_test_client.dart';

T success<T>(Either<Failure, T> result) => result.fold(
  (failure) => throw StateError('${failure.statusCode}: ${failure.message}'),
  (value) => value,
);

Failure failure<T>(Either<Failure, T> result) =>
    result.fold((value) => value, (_) => throw StateError('Expected Failure'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final fixtures = apiFixtures();
  late ApiTestClient client;
  late PromotionsRepositoryImpl promotions;
  late OrderRepositoryImpl orders;

  OrderQuoteParams params() => OrderQuoteParams(
    items: [QuoteProductParams(productId: 1, quantity: 3)],
    bundles: [QuoteBundleParams(promotionId: 8, quantity: 1)],
    couponCode: 'DEMO10',
    addressId: 1,
  );

  setUpAll(initializeApiTests);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    client = ApiTestClient();
    promotions = PromotionsRepositoryImpl(
      promotionsRemoteDataSource: PromotionsRemoteDataSourceImpl(
        dioConsumer: client.consumer,
      ),
    );
    orders = OrderRepositoryImpl(
      orderRemoteDataSource: OrderRemoteDataSourceImpl(
        dioConsumer: client.consumer,
      ),
      orderLocaleDataSource: OrderLocaleDataSourceImpl(
        sharedPreferences: await SharedPreferences.getInstance(),
      ),
    );
  });
  tearDown(() => client.dispose());

  test(
    'promotions list sends filters and retains pagination metadata',
    () async {
      client.body = fixtures['promotions'];
      final result = success(
        await promotions.getPromotions(
          params: const PromotionParams(
            page: 0,
            perPage: 1,
            type: 'buy_x_get_y',
          ),
        ),
      );
      expect(result.data.single.id, 1);
      expect(result.pageNumber, 0);
      expect(result.totalPages, 1);
      expect(result.totalDataCount, 1);
      final request = client.requests.single;
      expect(request.method, 'GET');
      expect(request.uri.path, '/api/v1/promotions');
      expect(request.queryParameters, {
        'page': 0,
        'perPage': 1,
        'type': 'buy_x_get_y',
      });
    },
  );

  test('promotion detail unwraps data', () async {
    final response = fixtures['promotionDetails'] as Map<String, dynamic>;
    client.body = {
      ...response,
      'data': {...response['data'] as Map, 'note': 'While stocks last'},
    };
    final result = success(await promotions.getPromotionDetails(id: 1));
    expect(result!.title, 'Demo Buy 2 Get 1');
    expect(result.note, 'While stocks last');
    expect(client.requests.single.uri.path, '/api/v1/promotions/1');
  });

  for (final role in ['buy', 'get', 'discount']) {
    test('promotion products reuses ProductModel with role $role', () async {
      client.body = fixtures['promotionProducts'];
      final result = success(
        await promotions.getPromotionProducts(
          id: 4,
          params: PromotionProductsParams(role: role, page: 1, perPage: 1),
        ),
      );
      expect(result.data.single.salePrice, 100);
      expect(result.data.single.promoPrice, 75);
      expect(result.data.single.promotions.last.type, 'bundle');
      expect(result.totalPages, 2);
      expect(client.requests.single.uri.path, '/api/v1/promotions/4/products');
      expect(client.requests.single.queryParameters, {
        'page': 1,
        'perPage': 1,
        'role': role,
      });
    });
  }

  test(
    'bundle list and detail preserve supplied prices and components',
    () async {
      client.body = fixtures['bundles'];
      final list = success(
        await promotions.getBundles(params: const PaginationParams(perPage: 1)),
      );
      expect(list.data.single.price, 250);
      expect(list.totalDataCount, 5);
      expect(client.requests.last.uri.path, '/api/v1/bundles');
      final response = fixtures['bundleDetails'] as Map<String, dynamic>;
      client.body = {
        ...response,
        'data': {...response['data'] as Map, 'note': 'ملاحظة الباقة'},
      };
      final detail = success(await promotions.getBundleDetails(id: 8));
      expect(detail!.price, 220);
      expect(detail.components, hasLength(2));
      expect(detail.note, 'ملاحظة الباقة');
      expect(client.requests.last.uri.path, '/api/v1/bundles/8');
    },
  );

  for (final empty in [null, []]) {
    test('all paginated endpoints handle data $empty', () async {
      client.body = {
        'data': empty,
        'pageNumber': 0,
        'totalPages': 0,
        'totalDataCount': 0,
      };
      expect(success(await promotions.getPromotions()).data, isEmpty);
      expect(success(await promotions.getBundles()).data, isEmpty);
      expect(
        success(await promotions.getPromotionProducts(id: 1)).data,
        isEmpty,
      );
      expect(client.requests.every((r) => r.queryParameters.isEmpty), isTrue);
    });
  }

  test(
    'nullable detail data stays null rather than fabricating a resource',
    () async {
      client.body = {'data': null};
      expect(success(await promotions.getPromotionDetails(id: 1)), isNull);
      expect(success(await promotions.getBundleDetails(id: 8)), isNull);
    },
  );

  test(
    'malformed list and detail responses become repository failures',
    () async {
      client.body = {'data': 'bad-data'};
      expect((await promotions.getPromotions()).isLeft(), isTrue);
      expect((await promotions.getBundles()).isLeft(), isTrue);
      expect((await promotions.getPromotionDetails(id: 1)).isLeft(), isTrue);
      expect((await promotions.getBundleDetails(id: 1)).isLeft(), isTrue);
    },
  );

  test(
    'quote sends only minimal request fields and unwraps mixed response',
    () async {
      client.body = fixtures['quotes'][0];
      final result = success(await orders.getOrderQuote(params: params()));
      expect(result.itemsTotal, 535);
      expect(result.total, 598);
      expect(result.lines[2].bundleId, 8);
      final request = client.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, '/api/v1/orders/quote');
      expect(request.data, params().toJson());
      expect(request.headers['Authorization'], 'Bearer test-token');
      expect(request.headers['Accept'], 'application/json');
      expect(request.headers['X-API-KEY'], 'test-key');
      expect(request.headers['Accept-Language'], 'en');
      expect(request.data.containsKey('payment_method'), isFalse);
    },
  );

  test('bundle-only quote omits items and optional fields', () async {
    client.body = fixtures['quotes'][0];
    success(
      await orders.getOrderQuote(
        params: OrderQuoteParams(
          bundles: [QuoteBundleParams(promotionId: 8, quantity: 1)],
        ),
      ),
    );
    expect(client.requests.single.data, {
      'bundles': [
        {'promotion_id': 8, 'quantity': 1},
      ],
    });
  });

  test('products-only quote handles nullable coupon', () async {
    client.body = fixtures['quotes'][1];
    final result = success(
      await orders.getOrderQuote(
        params: OrderQuoteParams(
          items: [QuoteProductParams(productId: 1, quantity: 2)],
        ),
      ),
    );
    expect(result.coupon, isNull);
    expect(result.hints.single.type, 'add_get_items');
    expect(client.requests.single.data.containsKey('bundles'), isFalse);
  });

  test(
    'invalid coupon remains a successful quote with backend message',
    () async {
      client.body = fixtures['quotes'][2];
      final result = success(await orders.getOrderQuote(params: params()));
      expect(result.coupon!.valid, isFalse);
      expect(
        result.coupon!.message,
        'This coupon cannot be combined with the applied offer',
      );
      expect(result.couponDiscountAmount, 0);
    },
  );

  for (final invalid in [
    null,
    {},
    {'items_total': 0},
  ]) {
    test(
      'malformed quote data $invalid returns Left instead of zero prices',
      () async {
        client.body = {'data': invalid};
        expect((await orders.getOrderQuote(params: params())).isLeft(), isTrue);
        expect(client.requests, hasLength(1));
      },
    );
  }

  for (final entry in [
    ('pricingChanged', 400),
    ('unavailable', 404),
    ('unauthorized', 401),
    ('validation', 422),
    ('rateLimit', 429),
  ]) {
    test(
      '${entry.$2} propagates structured failure through actual repositories',
      () async {
        client.status = entry.$2;
        client.body = switch (entry.$1) {
          'unauthorized' => fixtures['errors'][0],
          'validation' => fixtures['errors'][1],
          'rateLimit' => fixtures['errors'][2],
          _ => fixtures[entry.$1],
        };
        final quoteFailure = failure(
          await orders.getOrderQuote(params: params()),
        );
        final resourceFailure = failure(
          await promotions.getBundleDetails(id: 8),
        );
        final listFailure = failure(await promotions.getPromotions());
        for (final error in [quoteFailure, resourceFailure, listFailure]) {
          expect(error.statusCode, entry.$2);
          expect(error.message, (client.body as Map)['message']);
          expect(error.correlationId, (client.body as Map)['correlation_id']);
          if (entry.$2 == 400) expect(error.domainCode, 'pricing_changed');
          if (entry.$2 == 422) {
            expect(error.validationErrors['items.0.quantity'], isNotEmpty);
          }
          if (entry.$2 == 429) {
            expect(error.retryAfter, const Duration(seconds: 56));
            expect(error.rateLimitExceeded, isTrue);
          }
        }
        expect(client.requests, hasLength(3));
      },
    );
  }

  test(
    'network failure reaches Promotions and Orders repositories without retries',
    () async {
      client.exceptionType = DioExceptionType.connectionError;
      expect((await promotions.getPromotions()).isLeft(), isTrue);
      expect((await orders.getOrderQuote(params: params())).isLeft(), isTrue);
      expect(client.requests, hasLength(2));
    },
  );

  for (final language in Language.values) {
    test(
      'new contract requests normalize ${language.name} without changing unrelated requests',
      () async {
        ApiConfig.language = language;
        client.body = fixtures['promotions'];
        success(await promotions.getPromotions());
        client.body = fixtures['promotionDetails'];
        success(await promotions.getPromotionDetails(id: 1));
        client.body = fixtures['promotionProducts'];
        success(await promotions.getPromotionProducts(id: 1));
        client.body = fixtures['bundles'];
        success(await promotions.getBundles());
        client.body = fixtures['bundleDetails'];
        success(await promotions.getBundleDetails(id: 8));
        client.body = fixtures['quotes'][0];
        success(await orders.getOrderQuote(params: params()));
        expect(
          client.requests.map((r) => r.headers['Accept-Language']),
          everyElement(language == Language.english ? 'en' : 'ar'),
        );
        await client.consumer
            .get('unrelated')
            .factory((json) => json)
            .execute();
        expect(client.requests.last.headers['Accept-Language'], language.name);
      },
    );
  }

  for (final header in ['Accept-Language', 'accept-language']) {
    test('explicit request-level $header is preserved', () async {
      ApiConfig.language = Language.arabic;
      await client.consumer
          .get('test')
          .headers({header: 'en'})
          .factory((json) => json)
          .execute();
      final matches = client.requests.single.headers.entries.where(
        (e) => e.key.toLowerCase() == 'accept-language',
      );
      expect(matches, hasLength(1));
      expect(matches.single.value, 'en');
    });
  }

  test(
    'existing product list, details and wishlist opt into language contract',
    () async {
      ApiConfig.language = Language.kurdishSorani;
      final source = ProductRemoteDataSourceImpl(dioConsumer: client.consumer);
      client.body = fixtures['promotionProducts'];
      await source.getProducts(ProductParams());
      client.body = fixtures['productDetails'];
      final detail = await source.getProductDetails(4);
      expect(detail.id, 4);
      expect(detail.promoPrice, 75);
      expect(detail.promotions, hasLength(2));
      client.body = fixtures['promotionProducts'];
      await source.getWishList();
      expect(
        client.requests.map((r) => r.headers['Accept-Language']),
        everyElement('ar'),
      );
      expect(ApiConfig.language, Language.kurdishSorani);
    },
  );

  test(
    'generated Injectable registrations resolve the new data layer',
    () async {
      final getIt = GetIt.asNewInstance();
      addTearDown(getIt.reset);
      await getIt.init();
      expect(
        getIt<PromotionsRemoteDataSource>(),
        isA<PromotionsRemoteDataSourceImpl>(),
      );
      expect(
        getIt<PromotionsRepositoryImpl>(),
        same(getIt<PromotionsRepositoryImpl>()),
      );
      expect(
        getIt<OrderRepositoryImpl>().orderRemoteDataSource,
        isA<OrderRemoteDataSourceImpl>(),
      );
    },
  );
}
