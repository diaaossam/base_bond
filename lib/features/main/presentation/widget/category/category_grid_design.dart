import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../data/models/category_model.dart';
import 'category_item_design.dart';

class CategoriesGrid extends StatefulWidget {
  final bool shrinkWrap;
  final List<CategoryModel> categories;

  const CategoriesGrid({
    super.key,
    required this.categories,
    required this.shrinkWrap,
  });

  @override
  State<CategoriesGrid> createState() => CategoriesGridState();
}

class CategoriesGridState extends State<CategoriesGrid>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Animation<double>> _scaleAnimations;
  late List<Animation<double>> _fadeAnimations;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _initAnimations();
    _controller.forward();
  }

  void _initAnimations() {
    _scaleAnimations = List.generate(widget.categories.length, (index) {
      final start = (index * 0.08).clamp(0.0, 0.6);
      final end = (start + 0.35).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.88, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ),
      );
    });

    _fadeAnimations = List.generate(widget.categories.length, (index) {
      final start = (index * 0.08).clamp(0.0, 0.6);
      final end = (start + 0.3).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(start, end, curve: Curves.easeOut),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: GridView.builder(
        shrinkWrap: widget.shrinkWrap,
        padding: EdgeInsets.zero,
        physics: widget.shrinkWrap
            ? const NeverScrollableScrollPhysics()
            : const BouncingScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 0.88,
        ),
        itemCount: widget.categories.length,
        itemBuilder: (context, index) {
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimations[index].value,
                child: Opacity(
                  opacity: _fadeAnimations[index].value,
                  child: CategoryCardTile(
                    category: widget.categories[index],
                    index: index,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Horizontal animated category row used on Home.
class HomeCategoriesRow extends StatefulWidget {
  final List<CategoryModel> categories;

  const HomeCategoriesRow({super.key, required this.categories});

  @override
  State<HomeCategoriesRow> createState() => _HomeCategoriesRowState();
}

class _HomeCategoriesRowState extends State<HomeCategoriesRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CategoryItemDesign.iconDiameter.w + 46.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: widget.categories.length,
        separatorBuilder: (_, _) => SizedBox(width: 14.w),
        itemBuilder: (context, index) {
          final start = (index * 0.1).clamp(0.0, 0.7);
          final end = (start + 0.3).clamp(0.0, 1.0);
          final fade = CurvedAnimation(
            parent: _controller,
            curve: Interval(start, end, curve: Curves.easeOut),
          );
          final slide = Tween<Offset>(
            begin: const Offset(0.15, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: _controller,
              curve: Interval(start, end, curve: Curves.easeOutCubic),
            ),
          );

          return FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: CategoryItemDesign(
                category: widget.categories[index],
                index: index,
              ),
            ),
          );
        },
      ),
    );
  }
}
