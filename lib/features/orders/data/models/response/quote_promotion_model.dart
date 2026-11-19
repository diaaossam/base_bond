class QuotePromotionModel {
  QuotePromotionModel({
    this.id,
    this.type,
    this.title,
    this.applications,
    this.discountAmount,
  });

  QuotePromotionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] as num?;
    type = json['type'] as String?;
    title = json['title'] as String?;
    applications = json['applications'] as num?;
    discountAmount = json['discount_amount'] as num?;
  }

  num? id;
  String? type;
  String? title;
  num? applications;
  num? discountAmount;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'applications': applications,
    'discount_amount': discountAmount,
  };
}
