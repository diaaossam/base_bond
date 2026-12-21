import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/main/data/repositories/main_repository_impl.dart';
import 'package:bond/features/main/presentation/cubit/home_sections/home_section_items_cubit.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/widgets/product/product_item_widget.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_brand_card.dart';
import 'package:bond/features/promotions/presentation/widgets/discovery_widgets.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:bond/widgets/app_bar/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../config/dependencies/injectable_dependencies.dart';

@RoutePage()
class HomeSectionItemsScreen extends StatelessWidget {
  const HomeSectionItemsScreen({
    super.key,
    required this.sectionId,
    required this.title,
    required this.itemType,
  });

  final num sectionId;
  final String title;
  final String itemType;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              HomeSectionItemsCubit(sl<MainRepositoryImpl>())
                ..open(sectionId: sectionId, itemType: itemType),
        ),
        BlocProvider(create: (_) => sl<WishlistCubit>()),
      ],
      child: _HomeSectionItemsView(fallbackTitle: title, itemType: itemType),
    );
  }
}

class _HomeSectionItemsView extends StatelessWidget {
  const _HomeSectionItemsView({
    required this.fallbackTitle,
    required this.itemType,
  });

  final String fallbackTitle;
  final String itemType;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeSectionItemsCubit, BaseState<HomeSectionItemsData>>(
      builder: (context, state) {
        final data = state.data ?? const HomeSectionItemsData();
        final cubit = context.read<HomeSectionItemsCubit>();
        final title = data.section.displayTitle.isNotEmpty
            ? data.section.displayTitle
            : fallbackTitle;
        return Scaffold(
          appBar: CustomAppBar(title: title),
          body: RefreshIndicator(
            onRefresh: cubit.refresh,
            child: _body(context, state, data, cubit),
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    BaseState<HomeSectionItemsData> state,
    HomeSectionItemsData data,
    HomeSectionItemsCubit cubit,
  ) {
    if (data.unavailable) {
      return _status(
        DiscoveryEmpty(
          icon: Icons.hide_source_outlined,
          title: context.localizations.discoveryUnavailable,
          action: context.localizations.discoveryTryAgain,
          onAction: cubit.refresh,
        ),
      );
    }
    if (state.isLoading || state.isInitial) {
      return _status(
        DiscoverySkeleton(
          bundles: data.section.isBundle || itemType == homeSectionBundleType,
        ),
      );
    }
    if (state.isFailure && _isEmpty(data.section)) {
      return _status(
        DiscoveryEmpty(
          icon: Icons.wifi_off_rounded,
          title: context.localizations.discoveryLoadFailed,
          action: context.localizations.discoveryTryAgain,
          onAction: cubit.refresh,
        ),
      );
    }
    if (_isEmpty(data.section) && !data.hasMore) {
      return _status(
        DiscoveryEmpty(
          icon: Icons.inventory_2_outlined,
          title: _emptyTitle(context, data.section.itemType),
          message: _emptyMessage(context, data.section.itemType),
          action: context.localizations.discoveryRefresh,
          onAction: cubit.refresh,
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.pixels >=
            notification.metrics.maxScrollExtent - 240) {
          cubit.loadMore();
        }
        return false;
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          _items(context, data.section),
          SliverToBoxAdapter(child: _footer(context, data, cubit)),
        ],
      ),
    );
  }

  Widget _items(BuildContext context, HomeSectionModel section) {
    if (section.isProduct) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            mainAxisSpacing: 5.h,
            crossAxisSpacing: 5.h,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            final product = section.products[index];
            return ProductItemWidget(
              key: ValueKey(product.id),
              product: product,
              index: index,
              isLiked: product.isAddedToFavourite ?? false,
              onFavTapped: (liked) => _toggleWishlist(context, product, liked),
            );
          }, childCount: section.products.length),
        ),
      );
    }
    if (section.isBundle) {
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
        sliver: SliverList.builder(
          itemCount: section.bundles.length,
          itemBuilder: (context, index) {
            final bundle = section.bundles[index];
            return Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: BundleCard(
                bundle: bundle,
                onDetails: () {
                  final id = bundle.id;
                  if (id == null || id <= 0) return;
                  context.router.push(BundleDetailsRoute(bundleId: id));
                },
              ),
            );
          },
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      sliver: SliverList.builder(
        itemCount: section.brands.length,
        itemBuilder: (context, index) {
          final brand = section.brands[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: ProductBrandCard(
              name: brand.title?.trim() ?? '',
              logoUrl: brand.image?.trim() ?? '',
              brandId: brand.id,
            ),
          );
        },
      ),
    );
  }

  Widget _footer(
    BuildContext context,
    HomeSectionItemsData data,
    HomeSectionItemsCubit cubit,
  ) {
    if (data.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      );
    }
    if (data.pageFailure != null) {
      return TextButton(
        onPressed: cubit.loadMore,
        child: Text(context.localizations.discoveryTryAgain),
      );
    }
    return const SizedBox(height: 24);
  }

  Widget _status(Widget child) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
    );
  }

  void _toggleWishlist(BuildContext context, ProductModel product, bool liked) {
    if (ApiConfig.isGuest == true) {
      SettingsHelper().showGuestDialog(context);
      return;
    }
    product.isAddedToFavourite = liked;
    context.read<WishlistCubit>().toggleWishList(productId: product.id ?? 0, liked: liked);
  }

  bool _isEmpty(HomeSectionModel section) =>
      section.products.isEmpty &&
      section.bundles.isEmpty &&
      section.brands.isEmpty;

  String _emptyTitle(BuildContext context, String? itemType) {
    return switch (itemType) {
      homeSectionBundleType => context.localizations.bundleNoneTitle,
      homeSectionBrandType => context.localizations.noData,
      _ => context.localizations.noProductsTitle,
    };
  }

  String? _emptyMessage(BuildContext context, String? itemType) {
    return switch (itemType) {
      homeSectionBundleType => context.localizations.bundleNoneBody,
      homeSectionProductType => context.localizations.noProductsBody,
      _ => null,
    };
  }
}
