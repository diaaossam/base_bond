import 'package:flutter/material.dart';

/// Presentation primitives scoped to the order journey; app theme remains the source of tokens.
class OrderSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const OrderSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: c.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.outlineVariant.withValues(alpha: .45)),
        boxShadow: [
          BoxShadow(
            color: c.shadow.withValues(alpha: .045),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class OrderSectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  const OrderSectionHeading({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: c.primaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 21, color: c.onPrimaryContainer),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class OrderNotice extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool attention;
  const OrderNotice({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.attention = false,
  });
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final color = attention ? c.error : c.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: attention ? c.errorContainer : c.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: color, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool secondary;
  const OrderActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.secondary = false,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final reduced =
        MediaQuery.maybeOf(context)?.disableAnimations == true ||
        MediaQuery.maybeOf(context)?.accessibleNavigation == true;
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(double.infinity, 54)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      animationDuration: reduced
          ? Duration.zero
          : const Duration(milliseconds: 160),
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
      overlayColor: WidgetStatePropertyAll(
        (secondary ? c.primary : c.onPrimary).withValues(alpha: .12),
      ),
    );
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: Text(label, textAlign: TextAlign.center)),
        if (icon != null) ...[const SizedBox(width: 10), Icon(icon, size: 20)],
      ],
    );
    return secondary
        ? OutlinedButton(
            onPressed: onPressed,
            style: style.copyWith(
              side: WidgetStatePropertyAll(BorderSide(color: c.outlineVariant)),
            ),
            child: content,
          )
        : FilledButton(onPressed: onPressed, style: style, child: content);
  }
}

class ReceiptDivider extends StatelessWidget {
  const ReceiptDivider({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(
        painter: _PerforationPainter(
          Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    ),
  );
}

class _PerforationPainter extends CustomPainter {
  final Color color;
  _PerforationPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(
        Offset(x, 0),
        Offset((x + 4).clamp(0, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter oldDelegate) =>
      color != oldDelegate.color;
}
