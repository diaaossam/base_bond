import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/product/presentation/cubit/compare/compare_selection_cubit.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'compare_selection_placement.dart';

class CompareSelectionOverlay extends StatelessWidget {
  const CompareSelectionOverlay({
    super.key,
    required this.router,
    required this.child,
  });

  final RootStackRouter router;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: router,
      builder: (context, _) {
        final gap = _gap();
        return Stack(
          children: [
            child,
            if (gap >= 0)
              PositionedDirectional(
                start: 12.w,
                end: 12.w,
                bottom: gap.h,
                child: CompareSelectionBar(
                  onCompare: () => router.push(const ProductComparisonRoute()),
                ),
              ),
          ],
        );
      },
    );
  }

  double _gap() {
    try {
      return compareBarBottomGap(router.topRoute.name);
    } catch (_) {
      return -1;
    }
  }
}

class CompareSelectionBar extends StatelessWidget {
  const CompareSelectionBar({super.key, required this.onCompare});

  final VoidCallback onCompare;

  @override
  Widget build(BuildContext context) {
    if (lookupCompareSelection(context) == null) {
      return const SizedBox.shrink();
    }
    return BlocBuilder<CompareSelectionCubit, CompareSelectionState>(
      builder: (context, state) {
        final visible = state.products.isNotEmpty;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: visible
              ? _Bar(key: const ValueKey('compare-bar'), onCompare: onCompare)
              : const SizedBox.shrink(key: ValueKey('compare-bar-hidden')),
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({super.key, required this.onCompare});

  final VoidCallback onCompare;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final state = context.watch<CompareSelectionCubit>().state;
    final l10n = context.localizations;
    return Material(
      color: scheme.surfaceContainer,
      elevation: 8,
      shadowColor: scheme.shadow.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, 8.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.65)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46.h,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.products.length,
                      separatorBuilder: (_, _) => SizedBox(width: 8.w),
                      itemBuilder: (context, index) {
                        final product = state.products[index];
                        return _Thumbnail(
                          imageUrl: product.featureImage,
                          onRemove: () => context
                              .read<CompareSelectionCubit>()
                              .remove(product.id),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                AppText(
                  text: l10n.compareSelectedCount(
                    state.products.length,
                    CompareSelectionCubit.maxProducts,
                  ),
                  textSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
            Row(
              children: [
                TextButton(
                  key: const ValueKey('compare-clear'),
                  onPressed: () =>
                      context.read<CompareSelectionCubit>().clear(),
                  child: Text(l10n.compareClear),
                ),
                const Spacer(),
                FilledButton(
                  key: const ValueKey('compare-open'),
                  onPressed: state.canCompare ? onCompare : null,
                  child: Text(l10n.compare),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.imageUrl, required this.onRemove});

  final String? imageUrl;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final image = imageUrl == null || imageUrl!.trim().isEmpty
        ? AppImage.asset(Assets.images.logo.path, fit: BoxFit.contain)
        : AppImage.network(remoteImage: imageUrl!, fit: BoxFit.contain);
    return SizedBox(
      width: 46.w,
      height: 46.h,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: scheme.outline),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: image,
              ),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: GestureDetector(
              onTap: onRemove,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.error,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, size: 12.sp, color: scheme.onError),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
