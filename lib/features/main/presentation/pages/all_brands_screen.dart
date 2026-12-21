import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/presentation/widget/home/home_brands_section.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/presentation/cubit/brand/brand_cubit.dart';
import 'package:bond/widgets/app_bar/custom_app_bar.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

/// Full Brands listing screen opened from the Home Brands slider's "See More"
/// action. Reuses an ancestor [BrandCubit] when provided so already-fetched
/// brands display immediately without a duplicate API call.
class AllBrandsScreen extends StatelessWidget {
  const AllBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    BrandCubit? existingCubit;
    try {
      existingCubit = context.read<BrandCubit>();
    } catch (_) {
      existingCubit = null;
    }

    if (existingCubit != null) {
      return const _AllBrandsView();
    }

    return BlocProvider(
      create: (_) => sl<BrandCubit>()..getBrands(),
      child: const _AllBrandsView(),
    );
  }
}

class _AllBrandsView extends StatelessWidget {
  const _AllBrandsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: context.localizations.brands,
        showBackButton: true,
      ),
      body: BlocBuilder<BrandCubit, BaseState<List<BrandModel>>>(
        builder: (context, state) {
          final raw = state.data;
          if ((state.isLoading || state.isInitial) &&
              (raw == null || raw.isEmpty)) {
            return const _AllBrandsGridShimmer();
          }

          final brands = visibleHomeBrands(raw ?? const []);
          if (brands.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 56,
                      color: context.colorScheme.primary.withValues(alpha: 0.5),
                    ),
                    SizedBox(height: 12.h),
                    AppText(
                      text: context.localizations.noData,
                      textSize: 13,
                      fontWeight: FontWeight.w600,
                      color: context.colorScheme.onSurface,
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<BrandCubit>().getBrands(),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth >= 600 ? 4 : 3;
                return GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.all(16.w),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12.w,
                    mainAxisSpacing: 12.h,
                    childAspectRatio: 0.86,
                  ),
                  itemCount: brands.length,
                  itemBuilder: (context, index) => BrandSliderCard(
                    key: ValueKey('all_brand_card_${brands[index].id ?? index}'),
                    brand: brands[index],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _AllBrandsGridShimmer extends StatelessWidget {
  const _AllBrandsGridShimmer();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: 0.86,
      ),
      itemCount: 9,
      itemBuilder: (_, _) => Shimmer.fromColors(
        baseColor: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        highlightColor: scheme.surfaceContainerLowest,
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
      ),
    );
  }
}
