import 'package:auto_route/auto_route.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../../core/utils/app_size.dart';
import '../../../../../../config/router/app_router.gr.dart';
import '../../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../product/data/models/request/product_params.dart';
import '../../../cubit/banner/banners_cubit.dart';
import 'banner_indicator_design.dart';
import 'banner_shimmer.dart';

class HomeBannersImage extends StatefulWidget {
  final double? height;

  const HomeBannersImage({super.key, this.height});

  @override
  State<HomeBannersImage> createState() => _HomeBannersImageState();
}

class _HomeBannersImageState extends State<HomeBannersImage>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BannersCubit, BaseState<List<BannersModel>>>(
      builder: (context, state) {
        final data = _orderedBanners(state.data ?? []);
        if (state.isLoading) {
          return SliverToBoxAdapter(child: BannerShimmer());
        }
        return SliverToBoxAdapter(
          child: Visibility(
            visible: data.isNotEmpty,
            child: Column(
              children: [
                _buildAnimatedCarousel(data),
                SizedBox(height: SizeConfig.bodyHeight * .02),
                BannerIndicatorDesign(
                  count: data.length,
                  currentIndex: _currentIndex,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<BannersModel> _orderedBanners(List<BannersModel> data) {
    final banners = data.where((banner) => banner.isBanner).toList()
      ..sort(_compareByDisplayOrder);

    if (_currentIndex >= banners.length && banners.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _currentIndex = banners.length - 1);
        }
      });
    }

    return banners;
  }

  int _compareByDisplayOrder(BannersModel first, BannersModel second) {
    final orderCompare = first.normalizedDisplayOrder.compareTo(
      second.normalizedDisplayOrder,
    );
    if (orderCompare != 0) {
      return orderCompare;
    }
    return (first.id ?? 0).compareTo(second.id ?? 0);
  }

  Widget _buildAnimatedCarousel(List<BannersModel> data) {
    return CarouselSlider.builder(
      itemCount: data.length,
      itemBuilder: (context, index, realIndex) {
        return _buildBannerItem(data[index], index);
      },
      options: CarouselOptions(
        onPageChanged: (index, reason) {
          setState(() => _currentIndex = index);
        },
        viewportFraction: 0.9,
        height: widget.height ?? SizeConfig.bodyHeight * .25,
        initialPage: 0,
        enableInfiniteScroll: true,
        reverse: false,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 4),
        autoPlayAnimationDuration: const Duration(milliseconds: 800),
        autoPlayCurve: Curves.easeInOutCubic,
        scrollDirection: Axis.horizontal,
        scrollPhysics: const BouncingScrollPhysics(),
        enlargeCenterPage: true,
        enlargeFactor: 0.25,
        enlargeStrategy: CenterPageEnlargeStrategy.zoom,
      ),
    );
  }

  Widget _buildBannerItem(BannersModel banner, int index) {
    final isActive = index == _currentIndex;
    return GestureDetector(
      onTap: () {
        if (banner.ids != null && banner.ids!.isNotEmpty) {
          context.router.push(
            AllProductsRoute(
              title: context.localizations.products,
              initialParams: ProductParams(page: 1, ids: banner.ids),
              fromHome: true,
            ),
          );
        }
      },
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            margin: EdgeInsets.symmetric(
              horizontal: 4,
              vertical: isActive ? 0 : 12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22.r),
              boxShadow: [
                BoxShadow(
                  color: context.colorScheme.shadow.withValues(alpha: 0.12),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22.r),
              child: Hero(
                tag: 'banner_${banner.id}',
                child: AppImage.network(
                  remoteImage: banner.image ?? "",
                  fit: BoxFit.cover,
                  width: SizeConfig.screenWidth,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
