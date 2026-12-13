import '../confirmation/order_presentation.dart';
import 'package:bond/core/enum/deleivery_method.dart';
import 'package:bond/core/enum/payment_type.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:bond/features/orders/order_helper.dart';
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
            ..._deliveryRows(context),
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

  List<Widget> _deliveryRows(BuildContext context) {
    final method = orders.deliveryMethod;
    final divider = Divider(
      color: context.colorScheme.outline.withValues(alpha: 0.3),
    );
    final rows = <Widget>[];
    if (method == DeliveryMethod.pharmacy_pickup) {
      final name = orders.branchName;
      if (name != null) {
        rows.add(
          InfoRowDesign(
            icon: Icons.store_outlined,
            title: context.localizations.pharmacyPickup,
            value: name,
          ),
        );
        rows.add(divider);
      }
      final address = orders.branchAddress;
      if (address != null) {
        rows.add(
          InfoRowDesign(
            icon: Icons.location_on_outlined,
            title: context.localizations.pharmacyAddress,
            value: address,
          ),
        );
        rows.add(divider);
      }
      final branch = orders.pharmacyBranch;
      if (branch != null && branch.hasValidCoordinates) {
        rows.add(
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('order-branch-directions'),
              onPressed: () => OrderHelper().openLocationInMaps(
                lat: branch.latitude!,
                lon: branch.longitude!,
              ),
              icon: const Icon(Icons.near_me_outlined),
              label: Text(context.localizations.trackOnMap),
            ),
          ),
        );
        rows.add(divider);
      }
      return rows;
    }
    if (method == DeliveryMethod.home_delivery) {
      final address = orders.customerAddress;
      if (address != null) {
        rows.add(
          InfoRowDesign(
            icon: Icons.location_on_outlined,
            title: context.localizations.address,
            value: address,
          ),
        );
        rows.add(divider);
      }
    }
    return rows;
  }
}
