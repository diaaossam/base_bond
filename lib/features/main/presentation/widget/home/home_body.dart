import '../../../../promotions/presentation/widgets/home_offers_entries.dart';
import 'package:animate_do/animate_do.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/app_bar/custom_sliver_app_bar.dart';
import 'package:bond/widgets/design/pressable_scale.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/utils/api_config.dart';
import '../../../../settings/presentation/widgets/settings_helper.dart';
import '../category/home_categories_section.dart';
import 'banner/banners_design.dart';
import '../../../../product/data/models/request/product_params.dart';
import '../../../../product/presentation/widgets/product/product_section.dart';
import 'home_info_card.dart';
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

  Widget _headerAction({required String icon, required VoidCallback onTap}) {
    final scheme = context.colorScheme;
    return PressableScale(
      onTap: onTap,
      scale: 0.92,
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          shape: BoxShape.circle,
          border: Border.all(color: scheme.outline.withValues(alpha: 0.65)),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: AppImage.asset(icon, size: 16.r, color: scheme.onSurfaceVariant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        CustomSliverAppBar(
          expandedHeight: 88.h,
          toolbarHeight: kToolbarHeight,
          showLeading: false,
          title: innerBoxIsScrolled ? 'AlQahira' : '',
          titleWidget: innerBoxIsScrolled
              ? FadeIn(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    'AlQahira',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.sp,
                      letterSpacing: -0.2,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          flexibleSpace: const FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Center(child: HomeInfoCard()),
          ),
          actions: [
            _headerAction(
              icon: Assets.icons.searchNormal,
              onTap: () {
                context.router.push(
                  AllProductsRoute(
                    title: context.localizations.products,
                    initialParams: ProductParams(page: 1),
                    fromHome: true,
                  ),
                );
              },
            ),
            SizedBox(width: 6.w),
            _headerAction(
              icon: Assets.icons.notification,
              onTap: () {
                if (ApiConfig.isGuest == true) {
                  SettingsHelper().showGuestDialog(context);
                  return;
                }
                context.router.push(NotificationsRoute());
              },
            ),
            SizedBox(width: 10.w),
          ],
        ),
      ],
      body: CustomScrollView(
        slivers: [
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
