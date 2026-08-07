import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/widgets/design/pressable_scale.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../../core/extensions/color_extensions.dart';
import '../../../../../../../widgets/image_picker/app_image.dart';
import '../../../data/models/category_model.dart';

/// Compact modern category tile: soft tinted circle + title.
class CategoryItemDesign extends StatefulWidget {
  final CategoryModel category;
  final int index;
  final bool compact;

  const CategoryItemDesign({
    super.key,
    required this.category,
    required this.index,
    this.compact = false,
  });

  @override
  State<CategoryItemDesign> createState() => _CategoryItemDesignState();
}

class _CategoryItemDesignState extends State<CategoryItemDesign>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
      lowerBound: 0,
      upperBound: 1,
    );
    _scale = Tween<double>(begin: 1, end: 0.94).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final accent = _categoryAccent(scheme, widget.index);
    final size = widget.compact ? 64.w : 72.w;

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        context.router.push(
          CategoriesDetailsRoute(category: widget.category),
        );
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) => Transform.scale(
          scale: _scale.value,
          child: child,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    accent.withValues(alpha: 0.18),
                    accent.withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(
                  color: accent.withValues(alpha: 0.22),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: AppImage.network(
                  remoteImage: widget.category.image ?? '',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: 8.h),
            SizedBox(
              width: size + 8.w,
              child: AppText(
                text: widget.category.title ?? '',
                textSize: 9,
                fontWeight: FontWeight.w600,
                maxLines: 2,
                align: TextAlign.center,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _categoryAccent(ColorScheme scheme, int index) {
    final colors = [
      scheme.primary,
      scheme.tertiary,
      scheme.secondary,
      scheme.primary.withValues(alpha: 0.8),
      scheme.tertiary.withValues(alpha: 0.85),
      scheme.secondary.withValues(alpha: 0.9),
    ];
    return colors[index % colors.length];
  }
}

/// Alternate filled image card used in denser grids.
class CategoryCardTile extends StatelessWidget {
  final CategoryModel category;
  final int index;

  const CategoryCardTile({
    super.key,
    required this.category,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final accent = [
      scheme.primary,
      scheme.tertiary,
      scheme.secondary,
    ][index % 3];

    return PressableScale(
      onTap: () => context.router.push(
        CategoriesDetailsRoute(category: category),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.55)),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: accent.withValues(alpha: 0.08),
                child: AppImage.network(
                  remoteImage: category.image ?? '',
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(6.w, 6.h, 6.w, 8.h),
              child: AppText(
                text: category.title ?? '',
                textSize: 9,
                fontWeight: FontWeight.w600,
                maxLines: 1,
                align: TextAlign.center,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
