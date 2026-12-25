import 'package:bond/core/extensions/color_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import 'category_item_design.dart';

class CategoryShimmer extends StatelessWidget {
  const CategoryShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final base = scheme.outline.withValues(alpha: 0.45);
    final highlight = scheme.surfaceContainerHighest;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Shimmer.fromColors(
            baseColor: base,
            highlightColor: highlight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 72.w,
                  height: 14.h,
                  decoration: BoxDecoration(
                    color: scheme.shadow,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
                Container(
                  width: 52.w,
                  height: 22.h,
                  decoration: BoxDecoration(
                    color: scheme.shadow,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: CategoryItemDesign.iconDiameter.w + 46.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: 5,
            separatorBuilder: (_, _) => SizedBox(width: 14.w),
            itemBuilder: (context, index) {
              return Shimmer.fromColors(
                baseColor: base,
                highlightColor: highlight,
                child: Column(
                  children: [
                    Container(
                      width: CategoryItemDesign.iconDiameter.w,
                      height: CategoryItemDesign.iconDiameter.w,
                      decoration: BoxDecoration(
                        color: scheme.shadow,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      width: 48.w,
                      height: 10.h,
                      decoration: BoxDecoration(
                        color: scheme.shadow,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
