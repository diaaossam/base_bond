import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/presentation/widgets/product/product_section.dart';
import 'package:bond/features/promotions/presentation/widgets/home_offers_entries.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../category/home_categories_section.dart';
import 'banner/banners_design.dart';
import '../main_tab_app_bar.dart';
import 'our_services.dart';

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

  @override
  Widget build(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        const MainTabSliverAppBar(),
      ],
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          const HomeBannersImage(),
          const OurServicesDesign(),
          const SliverToBoxAdapter(child: HomeOffersEntries()),
          const HomeCategoriesSection(),
          SliverToBoxAdapter(child: SizedBox(height: 4.h)),
          ProductSection(
            title: context.localizations.bestSellers,
            actionText: context.localizations.seeAll,
            initialParams: const ProductParams(isBestSeller: true),
          ),
          ProductSection(
            title: context.localizations.newArrivals,
            actionText: context.localizations.seeAll,
            initialParams: const ProductParams(isNewArrival: true),
          ),
          ProductSection(
            title: context.localizations.recommendedProducts,
            actionText: context.localizations.seeAll,
            initialParams: const ProductParams(isFeatured: true),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 20.h)),
        ],
      ),
    );
  }
}
