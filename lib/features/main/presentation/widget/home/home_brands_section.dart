import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/presentation/pages/all_brands_screen.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/presentation/cubit/brand/brand_cubit.dart';
import 'package:bond/widgets/design/pressable_scale.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/section_header.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';

import 'banner/dynamic_banner_slot.dart';

const double _homeBrandCardWidth = 125;
const double _homeBrandCardHeight = 70;
const double _homeBrandListHeight = 82;
const double _homeBrandListVerticalPadding =
    (_homeBrandListHeight - _homeBrandCardHeight) / 2;

/// Filters and orders brands safely while preserving backend order for equal
/// or omitted `display_order` values. Does not impose an arbitrary item cap.
List<BrandModel> visibleHomeBrands(List<BrandModel> brands) {
  final indexed = <(int, BrandModel)>[];
  for (var i = 0; i < brands.length; i++) {
    final brand = brands[i];
    final status = brand.status?.trim().toLowerCase();
    if (status != null &&
        status.isNotEmpty &&
        status != 'active' &&
        status != 'enabled' &&
        status != 'published' &&
        status != 'live' &&
        status != '1' &&
        status != 'true') {
      continue;
    }
    indexed.add((i, brand));
  }

  if (indexed.length > 1) {
    indexed.sort((a, b) {
      final orderA = a.$2.displayOrder;
      final orderB = b.$2.displayOrder;
      if (orderA != null && orderB != null) {
        final cmp = orderA.compareTo(orderB);
        if (cmp != 0) return cmp;
      }
      return a.$1.compareTo(b.$1);
    });
  }

  return indexed.map((entry) => entry.$2).toList(growable: false);
}

/// Premium horizontal Brands carousel for the Home screen.
///
/// - Reuses [BrandCubit] without duplicating requests.
/// - Displays all returned brands (no arbitrary 6-brand limit).
/// - Sizes cards responsively so the next card is partially visible.
/// - Hides completely when empty.
class HomeBrandsSection extends StatelessWidget {
  const HomeBrandsSection({super.key});

  void _openAllBrands(BuildContext context) {
    final cubit = context.read<BrandCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<BrandCubit>.value(
          value: cubit,
          child: const AllBrandsScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BrandCubit, BaseState<List<BrandModel>>>(
      builder: (context, state) {
        final rawBrands = state.data;
        if ((state.isLoading || state.isInitial) &&
            (rawBrands == null || rawBrands.isEmpty)) {
          return const SliverToBoxAdapter(child: BrandsSectionShimmer());
        }

        final brands = visibleHomeBrands(rawBrands ?? const []);
        if (brands.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return SliverToBoxAdapter(
          child: Column(
            key: const ValueKey('home_brands_section'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: context.localizations.brands,
                actionText: context.localizations.seeMore,
                onActionTap: () => _openAllBrands(context),
              ),
              SizedBox(height: 6.h),
              SizedBox(
                height: _homeBrandListHeight,
                child: ListView.separated(
                  key: const ValueKey('home_brands_list'),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: _homeBrandListVerticalPadding,
                  ),
                  itemCount: brands.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => BrandSliderCard(
                    key: ValueKey('brand_card_${brands[index].id ?? index}'),
                    brand: brands[index],
                    width: _homeBrandCardWidth,
                    height: _homeBrandCardHeight,
                    showName: false,
                  ),
                ),
              ),
              SizedBox(height: 10.h),
            ],
          ),
        );
      },
    );
  }
}

/// Renders `BannerPosition.afterBrands` immediately below [HomeBrandsSection]
/// when brands are visible. When brands are empty/unavailable, this collapses
/// to zero height and the banners route to `home_bottom` without duplication.
class HomeBrandsBannerSliver extends StatelessWidget {
  const HomeBrandsBannerSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<BrandCubit, BaseState<List<BrandModel>>, bool>(
      selector: (state) => visibleHomeBrands(state.data ?? const []).isNotEmpty,
      builder: (context, isVisible) {
        if (!isVisible) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return const SliverBannerSlot(position: BannerPosition.afterBrands);
      },
    );
  }
}

/// Brand logo card with an optional visible name below the logo.
class BrandSliderCard extends StatelessWidget {
  const BrandSliderCard({
    super.key,
    required this.brand,
    this.width,
    this.height,
    this.showName = true,
  });

  final BrandModel brand;
  final double? width;
  final double? height;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final name = brand.title?.trim() ?? '';
    final displayName = name.isEmpty ? context.localizations.brand : name;
    final canOpen = brand.id != null && brand.id! > 0;
    final logoUrl = brand.image?.trim() ?? '';
    final logo = _BrandLogoArtwork(
      logoUrl: logoUrl,
      scheme: scheme,
      fit: BoxFit.contain,
    );

    return Semantics(
      button: canOpen,
      label: displayName,
      child: PressableScale(
        onTap: canOpen
            ? () => context.router.push(
                AllProductsRoute(
                  title: displayName,
                  initialParams: ProductParams(brandId: brand.id),
                ),
              )
            : null,
        child: Container(
          width: width,
          height: height,
          padding: showName
              ? EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 8.h)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: showName ? scheme.surfaceContainer : Colors.white,
            borderRadius: BorderRadius.circular(showName ? 16.r : 14),
            border: Border.all(
              color: showName
                  ? scheme.outline.withValues(alpha: 0.45)
                  : Colors.grey.withValues(alpha: 0.18),
              width: 1,
            ),
            boxShadow: [
              if (showName)
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: showName
              ? Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: scheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: logo,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    AppText(
                      text: displayName,
                      textSize: 9.5,
                      maxLines: 1,
                      align: TextAlign.center,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ],
                )
              : Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: logo,
                  ),
                ),
        ),
      ),
    );
  }
}

class _BrandLogoArtwork extends StatelessWidget {
  const _BrandLogoArtwork({
    required this.logoUrl,
    required this.scheme,
    required this.fit,
  });

  final String logoUrl;
  final ColorScheme scheme;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Icon(
        Icons.storefront_outlined,
        size: 26,
        color: scheme.primary.withValues(alpha: 0.7),
      ),
    );

    if (logoUrl.isEmpty) return fallback;
    final uri = Uri.tryParse(logoUrl);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return fallback;
    }

    final loading = SizedBox.expand(
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade100,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );

    if (uri.path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(
        logoUrl,
        fit: fit,
        placeholderBuilder: (_) => loading,
        errorBuilder: (_, error, stackTrace) => fallback,
        excludeFromSemantics: true,
      );
    }

    return Image(
      image: CachedNetworkImageProvider(logoUrl),
      fit: fit,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return loading;
      },
      errorBuilder: (_, error, stackTrace) => fallback,
    );
  }
}

/// Matching horizontal shimmer placeholder for [HomeBrandsSection].
class BrandsSectionShimmer extends StatelessWidget {
  const BrandsSectionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Column(
      key: const ValueKey('home_brands_shimmer'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Shimmer.fromColors(
            baseColor: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
            highlightColor: scheme.surfaceContainerLowest,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 96.w,
                  height: 18.h,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
                Container(
                  width: 64.w,
                  height: 24.h,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 6.h),
        SizedBox(
          height: _homeBrandListHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: 16.w,
              vertical: _homeBrandListVerticalPadding,
            ),
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, _) => Shimmer.fromColors(
              baseColor: scheme.surfaceContainerHighest.withValues(
                alpha: 0.7,
              ),
              highlightColor: scheme.surfaceContainerLowest,
              child: Container(
                width: _homeBrandCardWidth,
                height: _homeBrandCardHeight,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.grey.withValues(alpha: 0.18),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
      ],
    );
  }
}
