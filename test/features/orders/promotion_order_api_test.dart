import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/core/enum/language.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/orders/data/datasources/order_locale_data_source.dart';
import 'package:bond/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:bond/features/orders/data/repositories/order_repository_impl.dart';
import 'package:bond/features/orders/data/models/request/promotion_order_params.dart';
import 'package:bond/features/orders/data/models/request/order_quote_params.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../helpers/api_test_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeApiTests);
  late ApiTestClient client;
  late OrderRepositoryImpl repository;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    client = ApiTestClient();
    repository = OrderRepositoryImpl(
      orderRemoteDataSource: OrderRemoteDataSourceImpl(
        dioConsumer: client.consumer,
      ),
      orderLocaleDataSource: OrderLocaleDataSourceImpl(
        sharedPreferences: await SharedPreferences.getInstance(),
      ),
    );
  });
  tearDown(() => client.dispose());
  PromotionOrderParams request() => PromotionOrderParams(
    selections: OrderQuoteParams(
      bundles: [QuoteBundleParams(promotionId: 8, quantity: 2)],
      addressId: 1,
    ),
    payment: PaymentType.visa,
    expectedItemsTotal: 535.123456789,
    notes: 'test',
  );
  test(
    'new order API preserves minimal body, auth, language and response authority',
    () async {
      client.body = {
        'data': {
          'id': 13,
          'status': 'pending',
          'order_number': 'ORD-13',
          'payment_method': 'cash',
          'payment_status': 'unpaid',
          'total': 0,
          'checkout_url': null,
        },
      };
      ApiConfig.language = Language.kurdishSorani;
      final result = await repository.placePromotionOrder(params: request());
      result.fold((failure) => fail(failure.message), (order) {
        expect(order.total, 0);
        expect(order.paymentMethod, 'cash');
      });
      final sent = client.requests.single;
      expect(sent.method, 'POST');
      expect(sent.path, endsWith('orders'));
      expect(sent.headers['Accept-Language'], 'ar');
      expect(sent.headers['Authorization'], isNotNull);
      expect(sent.data, request().toJson());
      expect((sent.data as Map).containsKey('items'), isFalse);
    },
  );
  test(
    'structured pricing_changed is preserved without POST retries',
    () async {
      client.status = 400;
      client.body = {
        'message': 'Review totals',
        'errors': {'code': 'pricing_changed'},
      };
      final result = await repository.placePromotionOrder(params: request());
      result.fold((failure) {
        expect(failure.domainCode, 'pricing_changed');
        expect(failure.statusCode, 400);
      }, (_) => fail('Expected rejection'));
      expect(client.requests, hasLength(1));
    },
  );
  test(
    'timeout is returned as an uncertain transport failure without retry',
    () async {
      client.exceptionType = DioExceptionType.receiveTimeout;
      final result = await repository.placePromotionOrder(params: request());
      result.fold(
        (failure) => expect(failure.statusCode, anyOf(0, isNull)),
        (_) => fail('Expected timeout'),
      );
      expect(client.requests, hasLength(1));
    },
  );
}
