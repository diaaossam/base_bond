import '../confirmation/order_presentation.dart';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:flutter/material.dart';

import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../widgets/info_row_design.dart';

class OrderDetailsInfo extends StatelessWidget {
  final Orders orders;

  const OrderDetailsInfo({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: OrderSurface(
        child: Column(
          children: [
            OrderSectionHeading(
              icon: Icons.local_shipping_outlined,
              title: context.localizations.orderDeliveryDetails,
            ),
            const SizedBox(height: 18),
            if (orders.pharmacyBranch?.title?.trim().isNotEmpty == true &&
                orders.deliveryMethod == DeliveryMethod.pharmacy_pickup) ...[
              InfoRowDesign(
                icon: Icons.store_outlined,
                title: context.localizations.pharmacyPickup,
                value: orders.pharmacyBranch!.title!,
              ),
              Divider(
                color: context.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ],
            if (orders.deliveryAddress?.trim().isNotEmpty == true) ...[
              InfoRowDesign(
                icon: Icons.location_on_outlined,
                title: context.localizations.address,
                value: orders.deliveryAddress!,
              ),
              Divider(
                color: context.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ],
            if (orders.notes != null && orders.notes!.isNotEmpty) ...[
              InfoRowDesign(
                icon: Icons.note_alt_outlined,
                title: context.localizations.addNote,
                value: orders.notes ?? '',
              ),
              Divider(
                color: context.colorScheme.outline.withValues(alpha: 0.3),
              ),
            ],
            InfoRowDesign(
              icon: Icons.payment_outlined,
              title: context.localizations.paymentType,
              value: orders.paymentType != null
                  ? handlePaymentTypeToString(payment: orders.paymentType!)
                  : context.localizations.cash,
            ),
            if (orders.deliveryMethod != null) ...[
              Divider(
                color: context.colorScheme.outline.withValues(alpha: 0.3),
              ),
              InfoRowDesign(
                icon: orders.deliveryMethod == DeliveryMethod.pharmacy_pickup
                    ? Icons.store_outlined
                    : Icons.local_shipping_outlined,
                title: context.localizations.deliveryMethod,
                value: orders.deliveryMethod == DeliveryMethod.pharmacy_pickup
                    ? context.localizations.pharmacyPickup
                    : context.localizations.homeDelivery,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
