class QuoteHintModel {
  QuoteHintModel({
    this.promotionId,
    this.promotionTitle,
    this.type,
    this.count,
    this.amount,
  });

  QuoteHintModel.fromJson(Map<String, dynamic> json) {
    promotionId = json['promotion_id'] as num?;
    promotionTitle = json['promotion_title'] as String?;
    type = json['type'] as String?;
    count = json['count'] as num?;
    amount = json['amount'] as num?;
  }

  num? promotionId;
  String? promotionTitle;
  String? type;
  num? count;
  num? amount;

  Map<String, dynamic> toJson() => {
    'promotion_id': promotionId,
    'promotion_title': promotionTitle,
    'type': type,
    'count': count,
    'amount': amount,
  };
}
