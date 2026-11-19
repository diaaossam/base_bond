class QuoteCouponModel {
  QuoteCouponModel({this.code, this.valid, this.message, this.discountAmount});

  QuoteCouponModel.fromJson(Map<String, dynamic> json) {
    code = json['code'] as String?;
    valid = json['valid'] as bool?;
    message = json['message'] as String?;
    discountAmount = json['discount_amount'] as num?;
  }

  String? code;
  bool? valid;
  String? message;
  num? discountAmount;

  Map<String, dynamic> toJson() => {
    'code': code,
    'valid': valid,
    'message': message,
    'discount_amount': discountAmount,
  };
}
