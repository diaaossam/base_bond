import '../../../../../core/enum/payment_type.dart';
import 'order_quote_params.dart';

/// Server request only. Local CartItem persistence deliberately stays separate.
class PromotionOrderParams {
  final OrderQuoteParams selections;
  final PaymentType payment;
  final num expectedItemsTotal;
  final String? notes;

  PromotionOrderParams({
    required this.selections,
    required this.payment,
    required this.expectedItemsTotal,
    this.notes,
  }) {
    final address = selections.addressId;
    if (address == null ||
        !address.isFinite ||
        address <= 0 ||
        address != address.toInt()) {
      throw ArgumentError('A valid delivery address is required');
    }
    if (!expectedItemsTotal.isFinite || expectedItemsTotal < 0) {
      throw ArgumentError('A valid quoted items_total is required');
    }
  }

  Map<String, dynamic> toJson() => {
    ...selections.toJson(),
    'payment_method': payment.name,
    'expected_items_total': expectedItemsTotal,
    if (notes?.trim().isNotEmpty == true) 'notes': notes!.trim(),
  };
}
