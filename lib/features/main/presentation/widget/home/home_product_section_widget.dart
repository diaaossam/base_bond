import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/presentation/cubit/home_product_sections/home_product_sections_cubit.dart';
import 'package:bond/features/product/data/models/response/brand_model.dart';
import 'package:bond/features/product/presentation/cubit/brand/brand_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/product_horizontal_list.dart';
import 'package:bond/features/product/presentation/widgets/product/product_shimmer.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/section_header.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'banner/dynamic_banner_slot.dart';
import 'home_brands_section.dart';

/// Localized title helper for each curated Home product section.
String homeProductSectionTitle(
  BuildContext context,
  HomeProductSectionType type,
) {
  return switch (type) {
    HomeProductSectionType.featured => context.localizations.featured,
    HomeProductSectionType.newArrivals => context.localizations.newArrivals,
    HomeProductSectionType.bestSellers => context.localizations.bestSellers,
  };
}

/// Reusable horizontal product section sliver for Featured Products,
/// New Arrivals, and Best Sellers on the Home screen.
///
/// - Uses [BlocSelector] so each section rebuilds only when its own slice
///   changes.
/// - Displays at most [homeProductSectionMaxItems] (6) products horizontally
///   using existing product cards, wishlist, cart, pricing, and navigation.
/// - Hides empty sections completely with zero spacing.
/// - Provides independent retry on failure and Show All navigation with the
///   section's full paginated `ProductParams`.
class HomeProductSectionSliver extends StatelessWidget {
  const HomeProductSectionSliver({super.key, required this.type});

  final HomeProductSectionType type;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      HomeProductSectionsCubit,
      HomeProductSectionsState,
      HomeProductSectionSlice
    >(
      selector: (state) => state.sliceFor(type),
      builder: (context, slice) {
        return SliverToBoxAdapter(
          child: HomeProductSectionView(
            type: type,
            title: homeProductSectionTitle(context, type),
            slice: slice,
            onRetry: () => context.read<HomeProductSectionsCubit>().loadSection(
              type,
              forceRefresh: true,
            ),
            onShowAll: () => context.router.push(
              AllProductsRoute(
                title: homeProductSectionTitle(context, type),
                initialParams: type.params,
                fromHome: true,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Stateless presentation widget for a single horizontal product section.
class HomeProductSectionView extends StatelessWidget {
  const HomeProductSectionView({
    super.key,
    required this.type,
    required this.title,
    required this.slice,
    required this.onRetry,
    required this.onShowAll,
  });

  final HomeProductSectionType type;
  final String title;
  final HomeProductSectionSlice slice;
  final VoidCallback onRetry;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    if (slice.isLoading) {
      return ProductShimmer(key: ValueKey('section_shimmer_${type.name}'));
    }

    if (slice.isFailure) {
      final scheme = context.colorScheme;
      return Column(
        key: ValueKey('section_error_${type.name}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(
                  color: scheme.outline.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    text: context.localizations.somethingWentWrong,
                    textSize: 11,
                    align: TextAlign.center,
                    color: scheme.onSurfaceVariant,
                  ),
                  SizedBox(height: 4.h),
                  TextButton(
                    key: ValueKey('section_retry_${type.name}'),
                    onPressed: onRetry,
                    child: Text(context.localizations.discoveryTryAgain),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 8.h),
        ],
      );
    }

    if (slice.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      key: ValueKey('section_content_${type.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          actionText: context.localizations.seeMore,
          onActionTap: onShowAll,
        ),
        SizedBox(height: 6.h),
        ProductHorizontalList(
          products: slice.products,
          maxItems: homeProductSectionMaxItems,
        ),
        SizedBox(height: 8.h),
      ],
    );
  }
}

/// Renders the dynamic inline banner slot immediately following [type] when
/// that section is visible. When the section is empty or unavailable, this
/// collapses to zero height and its banners route to `home_bottom` via
/// [HomeBottomBannerSliver] without duplication.
class HomeProductSectionBannerSliver extends StatelessWidget {
  const HomeProductSectionBannerSliver({super.key, required this.type});

  final HomeProductSectionType type;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      HomeProductSectionsCubit,
      HomeProductSectionsState,
      _SectionBannerVisibility
    >(
      selector: (state) => _SectionBannerVisibility(
        isVisible: state.sliceFor(type).isVisible,
        mountedSlots: state.mountedHomeBannerSlots,
      ),
      builder: (context, data) {
        if (!data.isVisible) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverBannerSlot(
          position: type.bannerPosition,
          mountedHomeSlots: data.mountedSlots,
        );
      },
    );
  }
}

/// Renders the `home_bottom` dynamic banner slot, automatically including
/// fallback banners from empty/unavailable product or brand sections without
/// duplication.
class HomeBottomBannerSliver extends StatelessWidget {
  const HomeBottomBannerSliver({super.key});

  @override
  Widget build(BuildContext context) {
    BrandCubit? brandCubit;
    try {
      brandCubit = context.read<BrandCubit>();
    } catch (_) {
      brandCubit = null;
    }

    return BlocSelector<
      HomeProductSectionsCubit,
      HomeProductSectionsState,
      _MountedSlotsSelection
    >(
      selector: (state) => _MountedSlotsSelection(state.mountedHomeBannerSlots),
      builder: (context, selection) {
        if (brandCubit == null) {
          return SliverBannerSlot(
            position: BannerPosition.homeBottom,
            mountedHomeSlots: selection.slots,
          );
        }

        return BlocSelector<BrandCubit, BaseState<List<BrandModel>>, bool>(
          selector: (state) {
            if (state.isLoading || state.isInitial) return true;
            return visibleHomeBrands(state.data ?? const []).isNotEmpty;
          },
          builder: (context, brandsReserveSlot) {
            final effectiveSlots = brandsReserveSlot
                ? selection.slots
                : (Set<BannerPosition>.of(selection.slots)
                    ..remove(BannerPosition.afterBrands));
            return SliverBannerSlot(
              position: BannerPosition.homeBottom,
              mountedHomeSlots: effectiveSlots,
            );
          },
        );
      },
    );
  }
}

class _SectionBannerVisibility {
  const _SectionBannerVisibility({
    required this.isVisible,
    required this.mountedSlots,
  });

  final bool isVisible;
  final Set<BannerPosition> mountedSlots;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _SectionBannerVisibility &&
        isVisible == other.isVisible &&
        setEquals(mountedSlots, other.mountedSlots);
  }

  @override
  int get hashCode => Object.hash(isVisible, Object.hashAllUnordered(mountedSlots));
}

class _MountedSlotsSelection {
  const _MountedSlotsSelection(this.slots);

  final Set<BannerPosition> slots;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _MountedSlotsSelection && setEquals(slots, other.slots);
  }

  @override
  int get hashCode => Object.hashAllUnordered(slots);
}
