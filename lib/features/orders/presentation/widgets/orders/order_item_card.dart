import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import '../../../../../config/router/app_router.gr.dart';
import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../data/models/response/orders.dart';
import '../confirmation/order_presentation.dart';
import 'order_status_bagde.dart';

class OrderItemCard extends StatelessWidget {
  final Orders order;
  final int index;
  const OrderItemCard({super.key, required this.order, required this.index});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final media = MediaQuery.maybeOf(context);
    final reduced =
        media?.disableAnimations == true || media?.accessibleNavigation == true;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 10),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: OrderSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: c.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: c.primary,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${order.orderNumber ?? ''}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (order.createdAt != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              MaterialLocalizations.of(
                                context,
                              ).formatMediumDate(order.createdAt!),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: c.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OrderStatusBadge(orderType: order.status),
              if (order.address?.isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: c.onSurfaceVariant,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.address!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: c.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              OrderActionButton(
                label: context.localizations.details,
                secondary: true,
                icon: Icons.arrow_forward_rounded,
                onPressed: () =>
                    context.router.push(OrderDetailsRoute(order: order)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
