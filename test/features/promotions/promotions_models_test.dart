import 'package:bond/core/global_models/pagination_params.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/data/models/request/order_quote_params.dart';
import 'package:bond/features/orders/data/models/response/order_quote_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/promotions/data/models/request/promotion_params.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/features/promotions/data/models/response/promotion_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/api_test_client.dart';

void main() {
  final fixtures = apiFixtures();
  Map<String, dynamic> data(String name) =>
      Map<String, dynamic>.from(fixtures[name]['data'] as Map);
  Map<String, dynamic> quote(int index) =>
      Map<String, dynamic>.from(fixtures['quotes'][index]['data'] as Map);

  for (final type in [
    'buy_x_get_y',
    'buy_x_get_y_discount',
    'spend_x_get_y',
    'direct_discount',
    'future_type',
  ]) {
    test('promotion type $type is preserved without interpretation', () {
      final json = data('promotionDetails')..['type'] = type;
      final model = PromotionModel.fromJson(json);
      expect(model.type, type);
      expect(model.toJson()['type'], type);
      expect(model.buyQuantity, 2);
      expect(model.getDiscountPercentage, 100);
      expect(model.startsAt, DateTime.utc(2026, 10, 29, 20, 1, 55));
      expect(model.startsAt!.isUtc, isTrue);
      expect(model.endsAt, DateTime.utc(2027, 10, 30, 20, 1, 55));
      expect(model.description, isNull);
      expect(model.spendThreshold, isNull);
      expect(model.maxApplicationsPerOrder, isNull);
      expect(model.perCustomerLimit, isNull);
      expect(PromotionModel.fromJson(model.toJson()).toJson(), model.toJson());
    });
  }

  test('missing optional promotion fields and invalid dates are safe', () {
    final model = PromotionModel.fromJson({
      'type': 'new',
      'starts_at': 'bad-date',
    });
    expect(model.description, isNull);
    expect(model.discountAmount, isNull);
    expect(model.startsAt, isNull);
    expect(model.endsAt, isNull);
    expect(PromotionModel.fromJson({}).type, isNull);
  });

  test('all promotion rule fields retain supplied values', () {
    final model = PromotionModel.fromJson({
      'buy_quantity': 3,
      'get_quantity': 2,
      'get_discount_percentage': 50.5,
      'get_same_as_buy': false,
      'spend_threshold': 499.95,
      'discount_amount': 20.25,
      'discount_percentage': 10,
      'applies_to_all': true,
      'max_applications_per_order': 2,
      'per_customer_limit': 4,
      'is_exclusive': true,
      'combinable_with_coupons': false,
    });
    expect(model.spendThreshold, 499.95);
    expect(model.discountAmount, 20.25);
    expect(model.discountPercentage, 10);
    expect(model.getSameAsBuy, isFalse);
    expect(model.appliesToAll, isTrue);
    expect(model.maxApplicationsPerOrder, 2);
    expect(model.perCustomerLimit, 4);
    expect(model.isExclusive, isTrue);
    expect(model.combinableWithCoupons, isFalse);
  });

  test('bundle retains separate components and all backend amounts', () {
    final model = BundleModel.fromJson(data('bundleDetails'));
    expect(model.components, hasLength(2));
    expect(model.components[1].productId, 2);
    expect(model.components[1].quantity, 2);
    expect(model.components[1].unitPrice, 80);
    expect(
      model.components[1].toJson().keys,
      containsAll([
        'product_id',
        'sku',
        'title',
        'image',
        'quantity',
        'unit_price',
      ]),
    );
    expect(model.originalTotal, 280);
    expect(model.price, 220);
    expect(model.savingsAmount, 60);
    expect(model.savingsPercentage, 21.43);
    expect(model.maxApplicationsPerOrder, isNull);
    expect(model.perCustomerLimit, isNull);
    expect(model.startsAt!.isUtc, isTrue);
    expect(BundleModel.fromJson(model.toJson()).toJson(), model.toJson());
  });

  test(
    'bundle supports empty/null components, zero stock and fractional price',
    () {
      for (final components in [null, []]) {
        final model = BundleModel.fromJson({
          'available_units': 0,
          'price': 220.25,
          'components': components,
          'max_applications_per_order': null,
          'per_customer_limit': null,
        });
        expect(model.availableUnits, 0);
        expect(model.price, 220.25);
        expect(model.components, isEmpty);
        expect(model.savingsAmount, isNull);
      }
      expect(BundleModel.fromJson({}).components, isEmpty);
    },
  );

  for (final count in [0, 1, 2]) {
    test('product supports $count promotion summaries', () {
      final json = data('productDetails');
      json['promotions'] = (json['promotions'] as List).take(count).toList();
      final product = ProductModel.fromJson(json: json, isRemote: true);
      expect(product.promotions, hasLength(count));
      expect(product.promoPrice, 75);
      expect(product.salePrice, 100);
      if (count == 2) expect(product.promotions.last.type, 'bundle');
      final restored = ProductModel.fromJson(
        json: product.toJson(includePromotions: true),
        isRemote: false,
      );
      expect(restored.promoPrice, product.promoPrice);
      expect(
        restored.promotions.map((p) => p.toJson()).toList(),
        product.promotions.map((p) => p.toJson()).toList(),
      );
    });
  }

  test('legacy local product JSON and discount behavior are unchanged', () {
    final json = {
      'id': 1,
      'title': 'Legacy',
      'sale_price': 80,
      'discount_percentage': 20,
      'old_price': 100,
      'current_stock': '10',
      'total_views': '1',
      'total_reviews': '0',
      'images': <String>[],
    };
    final local = ProductModel.fromJson(json: json, isRemote: false);
    final remote = ProductModel.fromJson(json: json, isRemote: true);
    expect(local.promoPrice, isNull);
    expect(local.promotions, isEmpty);
    expect(local.oldPrice, 100);
    expect(remote.oldPrice, 100);
    expect(remote.salePrice, 80);
    expect(remote.discountPercentage, 20);
    final saved = local.toJson();
    expect(saved.containsKey('promo_price'), isFalse);
    expect(saved.containsKey('promotions'), isFalse);
    expect(ProductModel.fromJson(json: saved, isRemote: false).toJson(), saved);
    final noDiscount = ProductModel.fromJson(
      json: {'sale_price': 100, 'promo_price': null, 'promotions': null},
      isRemote: true,
    );
    expect(noDiscount.promoPrice, isNull);
    expect(noDiscount.promotions, isEmpty);
    expect(noDiscount.oldPrice, isNull);
  });

  test(
    'existing order/CartItem serialization does not add promotion fields',
    () {
      final product = ProductModel.fromJson(
        json: data('productDetails'),
        isRemote: true,
      );
      final params = CartParams(
        items: [CartItem(productId: 4, qty: 1, productModel: product)],
      );
      final json = params.toJson();
      expect(json.keys, [
        'address_id',
        'coupon_code',
        'note',
        'delivery_way',
        'payment_method',
        'pharmacy_branch_id',
        'items',
      ]);
      final item = (json['items'] as List).single as Map;
      expect(item.keys, [
        'product_id',
        'quantity',
        'stock',
        'price',
        'currentItemPrice',
        'product',
      ]);
      expect((item['product'] as Map).containsKey('promotions'), isFalse);
      expect((item['product'] as Map).containsKey('promo_price'), isFalse);
      expect(json.containsKey('expected_items_total'), isFalse);
      expect(json.containsKey('bundles'), isFalse);
    },
  );

  test(
    'quote requests support products-only, bundles-only and mixed selections',
    () {
      final product = QuoteProductParams(productId: 1, quantity: 3);
      final bundle = QuoteBundleParams(promotionId: 8, quantity: 1);
      expect(OrderQuoteParams(items: [product]).toJson(), {
        'items': [
          {'product_id': 1, 'quantity': 3},
        ],
      });
      expect(OrderQuoteParams(bundles: [bundle]).toJson(), {
        'bundles': [
          {'promotion_id': 8, 'quantity': 1},
        ],
      });
      expect(
        OrderQuoteParams(
          items: [product],
          bundles: [bundle],
          couponCode: 'CODE',
          addressId: 1,
        ).toJson(),
        {
          'items': [
            {'product_id': 1, 'quantity': 3},
          ],
          'bundles': [
            {'promotion_id': 8, 'quantity': 1},
          ],
          'coupon_code': 'CODE',
          'address_id': 1,
        },
      );
      expect(() => OrderQuoteParams(), throwsArgumentError);
      expect(
        () => QuoteProductParams(productId: 1, quantity: 0),
        throwsArgumentError,
      );
      expect(
        () => QuoteBundleParams(promotionId: 8, quantity: -1),
        throwsArgumentError,
      );
    },
  );

  test('quote request selection cannot be changed after validation', () {
    final items = [QuoteProductParams(productId: 1, quantity: 1)];
    final params = OrderQuoteParams(items: items);
    items.clear();
    expect(params.items, hasLength(1));
    expect(() => params.items.clear(), throwsUnsupportedError);
  });

  for (final index in [0, 1, 2]) {
    test('documented quote $index preserves all totals and nested data', () {
      final json = quote(index);
      final model = OrderQuoteModel.fromJson(json);
      expect(model.toJson(), json);
      if (index == 0) {
        expect(model.lines, hasLength(4));
        expect(model.lines.first.bundleId, isNull);
        expect(model.lines[2].bundleId, 8);
        expect(model.lines[2].productId, model.lines.first.productId);
        expect(model.lines[2].discountAmount, 25.71);
        expect(model.promotions, hasLength(3));
        expect(model.promotions.last.type, 'bundle');
        expect(model.coupon!.valid, isTrue);
        expect(model.itemsTotal, 535);
        expect(model.total, 598);
      } else if (index == 1) {
        expect(model.coupon, isNull);
        expect(model.hints.single.type, 'add_get_items');
        expect(model.hints.single.count, 1);
        expect(model.hints.single.amount, 0);
      } else {
        expect(model.coupon!.valid, isFalse);
        expect(model.coupon!.discountAmount, 0);
        expect(model.coupon!.message, contains('cannot be combined'));
      }
    });
  }

  test('bundle-only quote lines remain independent of product objects', () {
    final json = quote(0);
    json['lines'] = (json['lines'] as List)
        .where((line) => line['bundle_id'] != null)
        .toList();
    final model = OrderQuoteModel.fromJson(json);
    expect(model.lines, hasLength(2));
    expect(model.lines.every((line) => line.bundleId == 8), isTrue);
  });

  for (final hint in [
    'add_buy_items',
    'add_get_items',
    'spend_more',
    'limit_reached',
    'future_hint',
  ]) {
    test('hint $hint is represented without client-side rules', () {
      final json = quote(1);
      json['hints'][0]['type'] = hint;
      expect(OrderQuoteModel.fromJson(json).hints.single.type, hint);
    });
  }

  const totals = [
    'subtotal',
    'promotion_discount_amount',
    'items_total',
    'coupon_discount_amount',
    'shipping_price',
    'total',
  ];
  for (final value in [0, 240, 25.71]) {
    test('quote accepts numeric amount $value without rounding', () {
      final json = quote(1);
      for (final key in totals) {
        json[key] = value;
      }
      final model = OrderQuoteModel.fromJson(json);
      for (final key in totals) {
        expect(model.toJson()[key], value);
      }
    });
  }
  for (final key in totals) {
    test('quote rejects missing/null/string/invalid required $key', () {
      for (final invalid in [
        null,
        '0',
        true,
        {},
        double.nan,
        double.infinity,
      ]) {
        final json = quote(1)..[key] = invalid;
        expect(() => OrderQuoteModel.fromJson(json), throwsFormatException);
      }
      expect(
        () => OrderQuoteModel.fromJson(quote(1)..remove(key)),
        throwsFormatException,
      );
    });
  }

  test('nullable nested amounts are not converted to zero', () {
    final json = quote(1);
    json['lines'][0]['discount_amount'] = null;
    json['hints'][0]['amount'] = null;
    final model = OrderQuoteModel.fromJson(json);
    expect(model.lines.single.discountAmount, isNull);
    expect(model.hints.single.amount, isNull);
  });

  test('pagination parameters preserve indexing and documented filters', () {
    expect(const PaginationParams().toJson(), isEmpty);
    for (final page in [0, 1, 5]) {
      expect(
        PromotionParams(
          page: page,
          perPage: 100,
          type: 'direct_discount',
        ).toJson(),
        {'page': page, 'perPage': 100, 'type': 'direct_discount'},
      );
    }
    for (final role in ['buy', 'get', 'discount']) {
      expect(PromotionProductsParams(role: role).toJson(), {'role': role});
    }
    expect(
      () => const PaginationParams(perPage: 101).toJson(),
      throwsArgumentError,
    );
    expect(
      () => const PaginationParams(page: -1).toJson(),
      throwsArgumentError,
    );
  });
}
