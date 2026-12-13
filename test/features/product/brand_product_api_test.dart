import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses featured brands without reordering them', () {
    final brands = BrandModel.fromJsonList({
      'data': [
        {
          'id': 2,
          'title': 'Second',
          'image': ' https://example.com/second.jpg ',
          'is_featured': false,
          'display_order': 2,
          'status': 'active',
        },
        {
          'id': '1',
          'title': 'Test 1',
          'image': null,
          'is_featured': true,
          'display_order': 1,
          'status': 'active',
        },
      ],
    });

    expect(brands.map((brand) => brand.id), [2, 1]);
    expect(brands.first.image, 'https://example.com/second.jpg');
    expect(brands.first.isFeatured, isFalse);
    expect(brands.first.displayOrder, 2);
    expect(brands.last.isFeatured, isTrue);
    expect(brands.last.image, isNull);
    expect(const BrandParams().toJson(), isNull);
    expect(
      const BrandParams(featured: false, hasProducts: false).toJson(),
      isNull,
    );
    expect(const BrandParams(featured: true, hasProducts: true).toJson(), {
      'featured': 1,
      'has_products': 1,
    });
  });

  test('parses the nullable product brand for list and details payloads', () {
    final listed = ProductModel.fromJsonList({
      'data': [
        _productJson(brand: null),
        _productJson(brand: {'id': 1, 'title': 'Test 1', 'image': null}),
      ],
    });
    expect(listed.first.brand, isNull);
    expect(listed.first.brandLogoUrl, isNull);
    expect(listed.last.brand?.id, 1);
    expect(listed.last.brand?.title, 'Test 1');
    expect(listed.last.brandLogoUrl, isNull);

    final details = ProductModel.fromJson(
      json: _productJson(
        brand: {
          'id': 1,
          'title': 'Test 1',
          'image': ' https://example.com/brand.jpg ',
        },
      ),
      isRemote: true,
    );
    expect(details.brand?.id, 1);
    expect(details.brand?.title, 'Test 1');
    expect(details.brandLogoUrl, 'https://example.com/brand.jpg');

    final stored = ProductModel.fromJson(
      json: details.toJson(),
      isRemote: false,
    );
    expect(stored.brandLogoUrl, 'https://example.com/brand.jpg');

    final legacy = ProductModel.fromJson(
      json: _productJson(
        brand: {
          'id': 3,
          'name': 'Legacy',
          'logo_url': 'https://example.com/old.png',
        },
      ),
      isRemote: true,
    );
    expect(legacy.brand?.title, 'Legacy');
    expect(legacy.brandLogoUrl, 'https://example.com/old.png');

    final ignored = ProductModel.fromJson(
      json: _productJson(brand: 'Old brand'),
      isRemote: true,
    );
    expect(ignored.brand, isNull);
    expect(ignored.brandLogoUrl, isNull);
  });
}

Map<String, dynamic> _productJson({required dynamic brand}) {
  return {
    'id': 1,
    'title': 'ABILIFY 10MG 10/TAB',
    'brand': brand,
    'total_views': 0,
    'total_reviews': 0,
    'current_stock': 1,
    'sale_price': 220.5,
    'discount_percentage': 0,
  };
}
