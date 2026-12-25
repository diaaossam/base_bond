import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/presentation/cubit/banner/banners_cubit.dart';
import 'package:bond/features/main/presentation/cubit/home_product_sections/home_product_sections_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/product/presentation/cubit/brand/brand_cubit.dart';
import 'package:bond/features/promotions/presentation/widgets/home_offers_entries.dart';
import 'package:bond/features/settings/data/models/app_settings.dart';
import 'package:bond/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../category/home_categories_section.dart';
import 'banner/banners_design.dart';
import 'banner/dynamic_banner_slot.dart';
import '../main_tab_app_bar.dart';
import 'home_brands_section.dart';
import 'home_product_section_widget.dart';
import 'home_sections.dart';

class HomeBody extends StatefulWidget {
  const HomeBody({super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        BlocProvider.of<CartCubit>(context).getCartData();
      }
    });
  }

  Future<void> _onRefresh() {
    return Future.wait([
      context.read<BannersCubit>().getBanners(forceRefresh: true),
      context.read<BrandCubit>().getBrands(),
      context.read<HomeProductSectionsCubit>().loadAll(forceRefresh: true),
      context.read<CartCubit>().getCartData(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        const MainTabSliverAppBar(),
      ],
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            const SliverBannerSlot(position: BannerPosition.homeTop),
            const HomeBannersImage(),
            const SliverBannerSlot(position: BannerPosition.afterSlider),
            SliverToBoxAdapter(
              child:
                  BlocSelector<
                    SettingsCubit,
                    BaseState<AppSettings>,
                    ({String? offerIcon, String? bundleIcon})
                  >(
                    selector: (state) => (
                      offerIcon: state.data?.offerIcon,
                      bundleIcon: state.data?.bundleIcon,
                    ),
                    builder: (context, icons) => HomeOffersEntries(
                      offerIcon: icons.offerIcon,
                      bundleIcon: icons.bundleIcon,
                    ),
                  ),
            ),
            const HomeCategoriesSection(),
            const SliverBannerSlot(position: BannerPosition.afterCategories),
            const HomeBrandsSection(),
            const HomeBrandsBannerSliver(),
            const HomeProductSectionSliver(
              type: HomeProductSectionType.featured,
            ),
            const HomeProductSectionBannerSliver(
              type: HomeProductSectionType.featured,
            ),
            const HomeProductSectionSliver(
              type: HomeProductSectionType.newArrivals,
            ),
            const HomeProductSectionBannerSliver(
              type: HomeProductSectionType.newArrivals,
            ),
            const HomeProductSectionSliver(
              type: HomeProductSectionType.bestSellers,
            ),
            const HomeProductSectionBannerSliver(
              type: HomeProductSectionType.bestSellers,
            ),
            SliverToBoxAdapter(child: SizedBox(height: 4.h)),
            const HomeSections(),
            const HomeBottomBannerSliver(),
            SliverToBoxAdapter(child: SizedBox(height: 20.h)),
          ],
        ),
      ),
    );
  }
}
