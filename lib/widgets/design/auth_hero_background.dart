import 'package:bond/config/theme/color_scheme.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Soft gradient hero used on Login / Register screens.
class AuthHeroBackground extends StatelessWidget {
  final double heightFactor;
  final Widget? child;

  const AuthHeroBackground({
    super.key,
    this.heightFactor = 0.42,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final height = MediaQuery.sizeOf(context).height * heightFactor;

    // Always use a deep brand gradient so white logos/text stay readable.
    final Color start = isDark ? scheme.inversePrimary : scheme.primary;
    final Color mid = Color.lerp(start, scheme.tertiary, 0.28)!;
    final Color end = isDark
        ? scheme.primaryContainer
        : Color.lerp(start, scheme.primaryContainer, 0.55)!;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [start, mid, end],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          Positioned(
            top: -40.h,
            right: -30.w,
            child: _GlowOrb(
              size: 160.r,
              color: AppColorScheme.light.onPrimary.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            bottom: 40.h,
            left: -50.w,
            child: _GlowOrb(
              size: 140.r,
              color: scheme.secondary.withValues(alpha: 0.22),
            ),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
