import 'package:bond/core/global_models/generic_model.dart';

class BrandModel extends GenericModel {
  const BrandModel({
    required super.id,
    required super.title,
    this.image,
    this.isFeatured,
    this.displayOrder,
    this.status,
  });

  final String? image;
  final bool? isFeatured;
  final num? displayOrder;
  final String? status;

  factory BrandModel.fromJson(Map<String, dynamic> map) {
    final title = map['title'] ?? map['name'];
    return BrandModel(
      id: _asInt(map['id']),
      title: title is String ? title : null,
      image: _text(map['image']),
      isFeatured: map['is_featured'] is bool
          ? map['is_featured'] as bool
          : null,
      displayOrder: map['display_order'] is num
          ? map['display_order'] as num
          : null,
      status: _text(map['status']),
    );
  }

  static List<BrandModel> fromJsonList(Map<String, dynamic> response) {
    final List<dynamic> dataList = response['data'] as List<dynamic>;
    return dataList
        .whereType<Map>()
        .map((item) => BrandModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  @override
  Map<String, dynamic> toMap() => {
    ...super.toMap(),
    'image': image,
    'is_featured': isFeatured,
    'display_order': displayOrder,
    'status': status,
  };

  @override
  List<Object?> get props => [
    ...super.props,
    image,
    isFeatured,
    displayOrder,
    status,
  ];
}

class BrandParams {
  const BrandParams({this.featured, this.hasProducts});

  final bool? featured;
  final bool? hasProducts;

  Map<String, dynamic>? toJson() {
    final params = <String, dynamic>{
      if (featured == true) 'featured': 1,
      if (hasProducts == true) 'has_products': 1,
    };
    if (params.isEmpty) return null;
    return params;
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num && value == value.toInt()) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String? _text(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}
