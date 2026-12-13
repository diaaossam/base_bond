import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/product/data/datasources/product_remote_data_source.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/presentation/cubit/similar/similar_products_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/product_horizontal_list.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class SimilarProductsSection extends StatefulWidget {
  const SimilarProductsSection({super.key, required this.productId});

  final num productId;

  @override
  State<SimilarProductsSection> createState() => _SimilarProductsSectionState();
}

class _SimilarProductsSectionState extends State<SimilarProductsSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void didUpdateWidget(covariant SimilarProductsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId) _load();
  }

  void _load({bool force = false}) {
    lookupSimilarProducts(context)?.load(widget.productId, force: force);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = lookupSimilarProducts(context);
    if (cubit == null) return const SizedBox.shrink();
    return BlocBuilder<SimilarProductsCubit, BaseState<List<ProductModel>>>(
      bloc: cubit,
      builder: (context, state) {
        final products = state.data ?? const <ProductModel>[];
        if (state.isSuccess && products.isEmpty) {
          return const SizedBox.shrink();
        }
        final l10n = context.localizations;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8.h),
            SectionHeader(
              title: l10n.similarProducts,
              subtitle: l10n.similarProductsNote,
            ),
            if (state.isLoading || state.isInitial)
              const _SimilarProductsShimmer()
            else if (state.isFailure)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Expanded(
                      child: AppText(
                        text: _message(state.error, l10n.somethingWentWrong),
                        textSize: 12,
                        maxLines: 3,
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('similar-products-retry'),
                      onPressed: () => _load(force: true),
                      child: Text(l10n.discoveryTryAgain),
                    ),
                  ],
                ),
              )
            else
              ProductHorizontalList(
                key: ValueKey('similar-${widget.productId}'),
                products: products,
                maxItems: similarProductsLimit,
              ),
            SizedBox(height: 8.h),
          ],
        );
      },
    );
  }

  String _message(Object? error, String fallback) {
    final text = error?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }
}

class _SimilarProductsShimmer extends StatelessWidget {
  const _SimilarProductsShimmer();

  @override
  Widget build(BuildContext context) {
    final base = context.colorScheme.surfaceContainerHighest;
    return SizedBox(
      key: const ValueKey('similar-products-shimmer'),
      height: 180.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: 3,
        separatorBuilder: (_, _) => SizedBox(width: 12.w),
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
            baseColor: base,
            highlightColor: context.colorScheme.surface,
            child: Container(
              width: 148.w,
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          );
        },
      ),
    );
  }
}
