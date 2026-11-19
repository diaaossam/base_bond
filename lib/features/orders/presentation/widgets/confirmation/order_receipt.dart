import 'package:flutter/material.dart';
import '../../../../../core/enum/deleivery_method.dart';
import '../../../../../core/enum/order_type.dart';
import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../data/models/response/orders.dart';
import 'order_presentation.dart';

/// A read-only view of server-provided order data; no totals or status are inferred.
class OrderReceipt extends StatelessWidget {
  final Orders order;
  final bool showTotal;
  const OrderReceipt({super.key, required this.order, this.showTotal = true});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final l = context.localizations;
    final identity = order.orderNumber ?? order.id?.toString();
    final currency = order.currency ?? l.egp;
    return OrderSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.orderReceiptTitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.onSurfaceVariant,
                        letterSpacing: .8,
                      ),
                    ),
                    if (identity != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '#$identity',
                          key: const ValueKey('receipt-order-number'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.receipt_long_outlined, color: c.primary, size: 25),
            ],
          ),
          if (order.status != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: c.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  handleOrderTypeToString(code: order.status!),
                  key: const ValueKey('receipt-status'),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: c.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          if (order.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                MaterialLocalizations.of(
                  context,
                ).formatMediumDate(order.createdAt!),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: c.onSurfaceVariant,
                ),
              ),
            ),
          if (order.paymentStatus != null) ...[
            const SizedBox(height: 12),
            OrderReceiptRow(
              label: l.orderPaymentStatus,
              value: order.paymentStatus!,
            ),
          ],
          if (showTotal && order.total != null) ...[
            const ReceiptDivider(),
            Text(
              l.totalPrice,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${order.total} $currency',
              key: const ValueKey('receipt-total'),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: c.primary,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
          ],
          if (order.subtotal != null || order.shippingPrice != null) ...[
            const SizedBox(height: 18),
            if (order.subtotal != null)
              OrderReceiptRow(
                label: l.quoteSubtotal,
                value: '${order.subtotal} $currency',
              ),
            if (order.promotionDiscountAmount != null &&
                order.promotionDiscountAmount != 0)
              OrderReceiptRow(
                label: l.quotePromotionDiscount,
                value: '${order.promotionDiscountAmount} $currency',
              ),
            if (order.couponDiscountAmount != null &&
                order.couponDiscountAmount != 0)
              OrderReceiptRow(
                label: l.quoteCouponDiscount,
                value: '${order.couponDiscountAmount} $currency',
              ),
            if (order.shippingPrice != null)
              OrderReceiptRow(
                label: l.shippingCost,
                value: '${order.shippingPrice} $currency',
              ),
          ],
          if (order.deliveryMethod != null) ...[
            const ReceiptDivider(),
            OrderReceiptRow(
              label: l.deliveryMethod,
              value: order.deliveryMethod == DeliveryMethod.pharmacy_pickup
                  ? l.pharmacyPickup
                  : l.homeDelivery,
            ),
            if (order.deliveryMethod == DeliveryMethod.pharmacy_pickup &&
                order.pharmacyBranch?.title?.trim().isNotEmpty == true)
              OrderReceiptRow(
                label: l.pharmacyPickup,
                value: order.pharmacyBranch!.title!,
              ),
          ],
          if (order.deliveryAddress?.trim().isNotEmpty == true) ...[
            const ReceiptDivider(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined, size: 20, color: c.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.address,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        order.deliveryAddress!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class OrderReceiptRow extends StatelessWidget {
  final String label, value;
  final bool emphasized;
  const OrderReceiptRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked =
              constraints.maxWidth < 250 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.4;
          final labelWidget = Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: c.onSurfaceVariant,
            ),
          );
          final valueWidget = Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: emphasized ? c.primary : c.onSurface,
            ),
          );
          return stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelWidget,
                    const SizedBox(height: 4),
                    valueWidget,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: labelWidget),
                    const SizedBox(width: 16),
                    Flexible(child: valueWidget),
                  ],
                );
        },
      ),
    );
  }
}
