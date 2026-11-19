class QuoteLineModel {
  QuoteLineModel({
    this.productId,
    this.quantity,
    this.unitPrice,
    this.discountAmount,
    this.totalPrice,
    this.bundleId,
  });

  QuoteLineModel.fromJson(Map<String, dynamic> json) {
    productId = json['product_id'] as num?;
    quantity = json['quantity'] as num?;
    unitPrice = json['unit_price'] as num?;
    discountAmount = json['discount_amount'] as num?;
    totalPrice = json['total_price'] as num?;
    bundleId = json['bundle_id'] as num?;
  }

  num? productId;
  num? quantity;
  num? unitPrice;
  num? discountAmount;
  num? totalPrice;
  num? bundleId;

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'quantity': quantity,
    'unit_price': unitPrice,
    'discount_amount': discountAmount,
    'total_price': totalPrice,
    'bundle_id': bundleId,
  };
}
