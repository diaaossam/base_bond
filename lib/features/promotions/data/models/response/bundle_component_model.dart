class BundleComponentModel {
  BundleComponentModel({
    this.productId,
    this.sku,
    this.title,
    this.image,
    this.quantity,
    this.unitPrice,
  });

  BundleComponentModel.fromJson(Map<String, dynamic> json) {
    productId = json['product_id'] as num?;
    sku = json['sku'] as String?;
    title = json['title'] as String?;
    image = json['image'] as String?;
    quantity = json['quantity'] as num?;
    unitPrice = json['unit_price'] as num?;
  }

  num? productId;
  String? sku;
  String? title;
  String? image;
  num? quantity;
  num? unitPrice;

  Map<String, dynamic> toJson() => {
    'product_id': productId,
    'sku': sku,
    'title': title,
    'image': image,
    'quantity': quantity,
    'unit_price': unitPrice,
  };
}
