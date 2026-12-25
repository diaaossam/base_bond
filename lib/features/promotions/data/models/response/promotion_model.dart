class PromotionModel {
  PromotionModel({
    this.id,
    this.type,
    this.title,
    this.description,
    this.note,
    this.rule,
    this.image,
    this.buyQuantity,
    this.getQuantity,
    this.getDiscountPercentage,
    this.getSameAsBuy,
    this.spendThreshold,
    this.discountAmount,
    this.discountPercentage,
    this.appliesToAll,
    this.maxApplicationsPerOrder,
    this.perCustomerLimit,
    this.isExclusive,
    this.combinableWithCoupons,
    this.startsAt,
    this.endsAt,
  });

  PromotionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] as num?;
    type = json['type'] as String?;
    title = json['title'] as String?;
    description = json['description'] as String?;
    note = json['note'] as String?;
    rule = json['rule'] as String?;
    image = json['image'] as String?;
    buyQuantity = json['buy_quantity'] as num?;
    getQuantity = json['get_quantity'] as num?;
    getDiscountPercentage = json['get_discount_percentage'] as num?;
    getSameAsBuy = json['get_same_as_buy'] as bool?;
    spendThreshold = json['spend_threshold'] as num?;
    discountAmount = json['discount_amount'] as num?;
    discountPercentage = json['discount_percentage'] as num?;
    appliesToAll = json['applies_to_all'] as bool?;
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
  String? type;
  String? title;
  String? description;
  String? note;
  String? rule;
  String? image;
  num? buyQuantity;
  num? getQuantity;
  num? getDiscountPercentage;
  bool? getSameAsBuy;
  num? spendThreshold;
  num? discountAmount;
  num? discountPercentage;
  bool? appliesToAll;
  num? maxApplicationsPerOrder;
  num? perCustomerLimit;
  bool? isExclusive;
  bool? combinableWithCoupons;
  DateTime? startsAt;
  DateTime? endsAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'description': description,
    'note': note,
    'rule': rule,
    'image': image,
    'buy_quantity': buyQuantity,
    'get_quantity': getQuantity,
    'get_discount_percentage': getDiscountPercentage,
    'get_same_as_buy': getSameAsBuy,
    'spend_threshold': spendThreshold,
    'discount_amount': discountAmount,
    'discount_percentage': discountPercentage,
    'applies_to_all': appliesToAll,
    'max_applications_per_order': maxApplicationsPerOrder,
    'per_customer_limit': perCustomerLimit,
    'is_exclusive': isExclusive,
    'combinable_with_coupons': combinableWithCoupons,
    'starts_at': startsAt?.toIso8601String(),
    'ends_at': endsAt?.toIso8601String(),
  };
}
