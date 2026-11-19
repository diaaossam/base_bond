import 'quote_coupon_model.dart';
import 'quote_hint_model.dart';
import 'quote_line_model.dart';
import 'quote_promotion_model.dart';

class OrderQuoteModel {
  final List<QuoteLineModel> lines;
  final List<QuotePromotionModel> promotions;
  final List<QuoteHintModel> hints;
  final QuoteCouponModel? coupon;
  final num subtotal;
  final num promotionDiscountAmount;
  final num itemsTotal;
  final num couponDiscountAmount;
  final num shippingPrice;
  final num total;

  OrderQuoteModel.fromJson(Map<String, dynamic> json)
    : lines = (json['lines'] as List? ?? [])
          .map((item) => QuoteLineModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      promotions = (json['promotions'] as List? ?? [])
          .map(
            (item) =>
                QuotePromotionModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      hints = (json['hints'] as List? ?? [])
          .map((item) => QuoteHintModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      coupon = json['coupon'] == null
          ? null
          : QuoteCouponModel.fromJson(json['coupon'] as Map<String, dynamic>),
      subtotal = _requiredAmount(json, 'subtotal'),
      promotionDiscountAmount = _requiredAmount(
        json,
        'promotion_discount_amount',
      ),
      itemsTotal = _requiredAmount(json, 'items_total'),
      couponDiscountAmount = _requiredAmount(json, 'coupon_discount_amount'),
      shippingPrice = _requiredAmount(json, 'shipping_price'),
      total = _requiredAmount(json, 'total');

  static num _requiredAmount(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! num || !value.isFinite) {
      throw FormatException('Invalid or missing quote amount: $key');
    }
    return value;
  }

  Map<String, dynamic> toJson() => {
    'lines': lines.map((line) => line.toJson()).toList(),
    'promotions': promotions.map((promotion) => promotion.toJson()).toList(),
    'hints': hints.map((hint) => hint.toJson()).toList(),
    'coupon': coupon?.toJson(),
    'subtotal': subtotal,
    'promotion_discount_amount': promotionDiscountAmount,
    'items_total': itemsTotal,
    'coupon_discount_amount': couponDiscountAmount,
    'shipping_price': shippingPrice,
    'total': total,
  };
}
