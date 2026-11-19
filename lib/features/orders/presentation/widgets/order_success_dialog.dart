export 'confirmation/legacy_confetti.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/orders/data/models/response/orders.dart';
import 'package:flutter/material.dart';
import 'confirmation/order_confirmation.dart';
import 'confirmation/order_presentation.dart';

class OrderSuccessDialog extends StatelessWidget {
  final Orders order;
  final bool paymentSuccessful;
  const OrderSuccessDialog({
    super.key,
    required this.order,
    this.paymentSuccessful = false,
  });

  static Future<void> show({
    required BuildContext context,
    required Orders order,
    bool paymentSuccessful = false,
  }) {
    final media = MediaQuery.maybeOf(context);
    final reduced =
        media?.disableAnimations == true || media?.accessibleNavigation == true;
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: .65),
      transitionDuration: reduced
          ? Duration.zero
          : const Duration(milliseconds: 320),
      pageBuilder: (context, animation, secondaryAnimation) =>
          OrderSuccessDialog(
            order: order,
            paymentSuccessful: paymentSuccessful,
          ),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          reduced
          ? child
          : FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: SlideTransition(
                position: Tween(begin: const Offset(0, .025), end: Offset.zero)
                    .animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                child: child,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final l = context.localizations;
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.surfaceContainer,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .18),
                      blurRadius: 60,
                      offset: const Offset(0, 24),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: OrderConfirmation(
                    order: order,
                    title: paymentSuccessful
                        ? l.paymentSuccess
                        : l.orderPlacedSuccess,
                    message: paymentSuccessful
                        ? l.paymentSuccessMessage
                        : l.orderPlacedSuccess2,
                    actions: Column(
                      children: [
                        OrderActionButton(
                          label: l.trackOrder,
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () {
                            Navigator.of(context).pop();
                            context.router.pushAndPopUntil(
                              MainLayoutRoute(),
                              predicate: (route) => false,
                            );
                            context.router.push(
                              OrderDetailsRoute(order: order),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        OrderActionButton(
                          label: l.home,
                          secondary: true,
                          onPressed: () {
                            Navigator.of(context).pop();
                            context.router.pushAndPopUntil(
                              MainLayoutRoute(),
                              predicate: (route) => false,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
