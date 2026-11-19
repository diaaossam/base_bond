import 'package:flutter/material.dart';
import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../data/models/response/orders.dart';
import 'order_receipt.dart';
import 'order_success_seal.dart';

class OrderConfirmation extends StatefulWidget {
  final Orders order;
  final String title, message;
  final Widget actions;
  final Widget? notice;
  const OrderConfirmation({
    super.key,
    required this.order,
    required this.title,
    required this.message,
    required this.actions,
    this.notice,
  });
  @override
  State<OrderConfirmation> createState() => _OrderConfirmationState();
}

class _OrderConfirmationState extends State<OrderConfirmation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  bool _started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.maybeOf(context);
    if (media?.disableAnimations == true ||
        media?.accessibleNavigation == true) {
      _entrance.stop();
      _entrance.value = 1;
      _started = true;
    } else if (!_started) {
      _started = true;
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                c.primaryContainer.withValues(alpha: .55),
                c.surfaceContainer.withValues(alpha: 0),
              ],
            ),
          ),
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _entrance,
                builder: (context, _) =>
                    OrderSuccessSeal(progress: _entrance.value),
              ),
              Text(
                context.localizations.orderThanks,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: c.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: c.onSurface,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: c.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedBuilder(
          animation: _entrance,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OrderReceipt(order: widget.order),
                if (widget.notice != null) widget.notice!,
                const SizedBox(height: 22),
                widget.actions,
              ],
            ),
          ),
          builder: (context, child) {
            final t = const Interval(
              .15,
              1,
              curve: Curves.easeOutCubic,
            ).transform(_entrance.value);
            return Opacity(
              opacity: t,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 16),
                child: child,
              ),
            );
          },
        ),
      ],
    );
  }
}
