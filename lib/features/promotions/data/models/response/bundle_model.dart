import 'bundle_component_model.dart';

class BundleModel {
  BundleModel({
    this.id,
    this.title,
    this.description,
    this.note,
    this.image,
    this.originalTotal,
    this.price,
    this.savingsAmount,
    this.savingsPercentage,
    this.availableUnits,
    this.components = const [],
    this.maxApplicationsPerOrder,
    this.perCustomerLimit,
    this.isExclusive,
    this.combinableWithCoupons,
    this.startsAt,
    this.endsAt,
  });

  BundleModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] as num?;
    title = json['title'] as String?;
    description = json['description'] as String?;
    note = json['note'] as String?;
    image = json['image'] as String?;
    originalTotal = json['original_total'] as num?;
    price = json['price'] as num?;
    savingsAmount = json['savings_amount'] as num?;
    savingsPercentage = json['savings_percentage'] as num?;
    availableUnits = json['available_units'] as num?;
    components = (json['components'] as List? ?? [])
        .map(
          (item) => BundleComponentModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
    maxApplicationsPerOrder = json['max_applications_per_order'] as num?;
    perCustomerLimit = json['per_customer_limit'] as num?;
    isExclusive = json['is_exclusive'] as bool?;
    combinableWithCoupons = json['combinable_with_coupons'] as bool?;
    startsAt = json['starts_at'] is String
        ? DateTime.tryParse(json['starts_at'] as String)
        : null;
    endsAt = json['ends_at'] is String
        ? DateTime.tryParse(json['ends_at'] as String)
        : null;
  }

  num? id;
  String? title;
  String? description;
  String? note;
  String? image;
  num? originalTotal;
  num? price;
  num? savingsAmount;
  num? savingsPercentage;
  num? availableUnits;
  List<BundleComponentModel> components = [];
  num? maxApplicationsPerOrder;
  num? perCustomerLimit;
  bool? isExclusive;
  bool? combinableWithCoupons;
  DateTime? startsAt;
  DateTime? endsAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'note': note,
    'image': image,
    'original_total': originalTotal,
    'price': price,
    'savings_amount': savingsAmount,
    'savings_percentage': savingsPercentage,
    'available_units': availableUnits,
    'components': components.map((item) => item.toJson()).toList(),
    'max_applications_per_order': maxApplicationsPerOrder,
    'per_customer_limit': perCustomerLimit,
    'is_exclusive': isExclusive,
    'combinable_with_coupons': combinableWithCoupons,
    'starts_at': startsAt?.toIso8601String(),
    'ends_at': endsAt?.toIso8601String(),
  };
}
