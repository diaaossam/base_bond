class OrderQuoteParams {
  final List<QuoteProductParams> items;
  final List<QuoteBundleParams> bundles;
  final String? couponCode;
  final num? addressId;

  OrderQuoteParams({
    List<QuoteProductParams> items = const [],
    List<QuoteBundleParams> bundles = const [],
    this.couponCode,
    this.addressId,
  }) : items = List.unmodifiable(items),
       bundles = List.unmodifiable(bundles) {
    if (items.isEmpty && bundles.isEmpty) {
      throw ArgumentError('A quote requires at least one product or bundle');
    }
  }

  Map<String, dynamic> toJson() => {
    if (items.isNotEmpty) 'items': items.map((item) => item.toJson()).toList(),
    if (bundles.isNotEmpty)
      'bundles': bundles.map((bundle) => bundle.toJson()).toList(),
    if (couponCode != null) 'coupon_code': couponCode,
    if (addressId != null) 'address_id': addressId,
  };
}

class QuoteProductParams {
  final int productId;
  final int quantity;

  QuoteProductParams({required this.productId, required this.quantity}) {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be at least 1');
    }
  }

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'quantity': quantity,
  };
}

class QuoteBundleParams {
  final int promotionId;
  final int quantity;

  QuoteBundleParams({required this.promotionId, required this.quantity}) {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be at least 1');
    }
  }

  Map<String, dynamic> toJson() => {
    'promotion_id': promotionId,
    'quantity': quantity,
  };
}
