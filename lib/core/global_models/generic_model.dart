import 'package:equatable/equatable.dart';

class GenericModel extends Equatable {
  final int? id;
  final String? title;
  final num? shippingPrice;
  final String? image;
  final int? productsCount;

  const GenericModel({
    required this.id,
    required this.title,
    this.shippingPrice,
    this.image,
    this.productsCount,
  });

  factory GenericModel.fromJson(Map<String, dynamic> map) => GenericModel(
    id: map['id'],
    title: map['title'] ?? map['name'],
    shippingPrice: map['shipping_price'],
    image: map['image'] is String ? map['image'] as String : null,
    productsCount: int.tryParse(
      '${map['products_count'] ?? map['product_count']}',
    ),
  );

  static List<GenericModel> fromJsonList(Map<String, dynamic> response) {
    final List<dynamic> dataList = response['data'] as List<dynamic>;
    return dataList
        .map((item) => GenericModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static List<GenericModel> fromJsonCitiesList(Map<String, dynamic> response) {
    final List<dynamic> dataList = response['data']['cities'] as List<dynamic>;
    return dataList
        .map((item) => GenericModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toMap() => {
    "id": id,
    "title": title,
    if (shippingPrice != null) "shipping_price": shippingPrice,
    if (image != null) "image": image,
    if (productsCount != null) "products_count": productsCount,
  };

  @override
  List<Object?> get props => [id, title, shippingPrice, image, productsCount];
}
