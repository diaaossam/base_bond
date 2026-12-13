import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/utils/app_constant.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/presentation/cubit/compare/compare_selection_cubit.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CompareProductButton extends StatelessWidget {
  const CompareProductButton({
    super.key,
    required this.product,
    this.labeled = false,
  });

  final ProductModel product;
  final bool labeled;

  @override
  Widget build(BuildContext context) {
    if (lookupCompareSelection(context) == null) {
      return const SizedBox.shrink();
    }
    return BlocSelector<CompareSelectionCubit, CompareSelectionState, bool>(
      selector: (state) => state.contains(product.id),
      builder: (context, selected) {
        final scheme = context.colorScheme;
        final foreground = selected ? scheme.onPrimary : scheme.primary;
        final background = selected
            ? scheme.primary
            : scheme.surface.withValues(alpha: 0.94);
        return Padding(
          padding: EdgeInsets.only(top: labeled ? 12.h : 0),
          child: Material(
            color: background,
            elevation: labeled ? 0 : 1,
            shadowColor: scheme.shadow.withValues(alpha: 0.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(labeled ? 12.r : 20.r),
              side: BorderSide(
                color: selected
                    ? scheme.primary
                    : scheme.outline.withValues(alpha: 0.7),
              ),
            ),
            child: InkWell(
              onTap: () => _toggle(context),
              customBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(labeled ? 12.r : 20.r),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: labeled ? 12.w : 7.w,
                  vertical: labeled ? 8.h : 7.h,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.compare_arrows, size: 16.sp, color: foreground),
                    if (labeled) ...[
                      SizedBox(width: 6.w),
                      AppText(
                        text: context.localizations.compare,
                        textSize: 12,
                        fontWeight: FontWeight.w700,
                        color: foreground,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _toggle(BuildContext context) {
    final result = context.read<CompareSelectionCubit>().toggle(product);
    if (result == CompareToggleResult.limit) {
      AppConstant.showCustomSnakeBar(
        context,
        context.localizations.compareLimit,
        false,
      );
    }
  }
}
