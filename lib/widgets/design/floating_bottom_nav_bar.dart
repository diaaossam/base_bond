import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/data/models/nav_enum.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef NavBadgeBuilder = Widget Function(Widget icon);

/// Floating, rounded bottom navigation with animated active pill.
class FloatingBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<UserNavItem> items;
  final NavBadgeBuilder? cartBadgeBuilder;

  const FloatingBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.cartBadgeBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, bottomInset > 0 ? 8.h : 12.h),
      child: Material(
        color: scheme.surfaceContainer.withValues(alpha: 0),
        child: Container(
          height: 68.h.clamp(kMinInteractiveDimension, double.infinity),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(28.r),
            border: Border.all(
              color: scheme.outline.withValues(alpha: 0.6),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.14),
                blurRadius: 28,
                offset: const Offset(0, 10),
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isActive = index == currentIndex;
              return Expanded(
                child: _NavItem(
                  item: item,
                  isActive: isActive,
                  onTap: () => onTap(index),
                  badgeBuilder: item == UserNavItem.cart
                      ? cartBadgeBuilder
                      : null,
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final UserNavItem item;
  final bool isActive;
  final VoidCallback onTap;
  final NavBadgeBuilder? badgeBuilder;

  const _NavItem({
    required this.item,
    required this.isActive,
    required this.onTap,
    this.badgeBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final activeColor = scheme.primary;
    final inactiveColor = scheme.onSurfaceVariant;
    final iconColor = isActive ? activeColor : inactiveColor;
    final iconAsset = item.iconAsset(isActive: isActive);
    final iconKey = ValueKey('${item.name}_$isActive');

    Widget icon = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        );
      },
      child: iconAsset == null
          ? Icon(Icons.menu_rounded, key: iconKey, size: 22.r, color: iconColor)
          : AppImage.asset(
              iconAsset,
              key: iconKey,
              size: 22.r,
              color: iconColor,
            ),
    );

    if (badgeBuilder != null) {
      icon = badgeBuilder!(icon);
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      splashColor: activeColor.withValues(alpha: 0.08),
      highlightColor: activeColor.withValues(alpha: 0.04),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        decoration: BoxDecoration(
          color: isActive
              ? activeColor.withValues(alpha: 0.12)
              : activeColor.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            SizedBox(height: 4.h),
            AppText(
              text: item.title,
              textSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive ? activeColor : inactiveColor,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
