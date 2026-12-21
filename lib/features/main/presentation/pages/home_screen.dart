import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/presentation/cubit/banner/banners_cubit.dart';
import 'package:bond/features/main/presentation/cubit/home_product_sections/home_product_sections_cubit.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/brand/brand_cubit.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/dependencies/injectable_dependencies.dart';
import '../widget/home/banner/banner_presentation_coordinator.dart';
import '../widget/home/home_body.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _interstitialAttemptedForThisEntry = false;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => sl<BannersCubit>()),
        BlocProvider(create: (context) => sl<BrandCubit>()..getBrands()),
        BlocProvider(
          create: (context) =>
              HomeProductSectionsCubit(sl<ProductRepositoryImpl>())..loadAll(),
        ),
        BlocProvider(create: (context) => sl<WishlistCubit>()),
      ],
      child: BlocListener<BannersCubit, BaseState<List<BannersModel>>>(
        listenWhen: (previous, current) =>
            current.isSuccess && previous.data != current.data,
        listener: (context, state) {
          _scheduleBannerPresentation(context, state.data ?? const []);
        },
        child: const Scaffold(body: HomeBody()),
      ),
    );
  }

  void _scheduleBannerPresentation(
    BuildContext listenerContext,
    List<BannersModel> banners,
  ) {
    if (banners.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !listenerContext.mounted) return;
      final route = ModalRoute.of(listenerContext);
      if (route != null && !route.isCurrent) return;
      final tabsRouter = TabsRouterScope.of(listenerContext)?.controller;
      if (tabsRouter != null && tabsRouter.current.name != HomeRoute.name) {
        return;
      }

      final allowInterstitial = !_interstitialAttemptedForThisEntry;
      _interstitialAttemptedForThisEntry = true;

      BannerPresentationCoordinator.instance.handleHomeBanners(
        context: listenerContext,
        banners: banners,
        allowInterstitial: allowInterstitial,
        isHostReady: () => mounted,
      );
    });
  }
}
