import 'package:auto_route/auto_route.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/floating_assistant/presentation/widget/floating_assistant_widget.dart';
import 'package:bond/features/main/data/models/nav_enum.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:bond/widgets/design/floating_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../config/router/app_router.gr.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../config/theme/color_scheme.dart';
import '../widget/main_tab_app_bar.dart';

@RoutePage()
class MainLayoutScreen extends StatefulWidget {
  final int? initialIndex;

  const MainLayoutScreen({super.key, this.initialIndex});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  bool _initialIndexApplied = false;
  bool _openingCustomerSupport = false;

  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().getCartData();
  }

  List<PageRouteInfo> _buildRoutes(BuildContext context) {
    return [
      HomeRoute(),
      FavouriteProductsRoute(),
      OrdersRoute(type: "orders", title: context.localizations.myOrders),
      CartRoute(),
      SettingsRoute(),
    ];
  }

  Future<void> _openCustomerSupport() async {
    if (_openingCustomerSupport) return;

    _openingCustomerSupport = true;
    try {
      await SettingsHelper().openCustomerSupport(context);
    } finally {
      _openingCustomerSupport = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final routes = _buildRoutes(context);
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final assistant = FloatingAssistantWidget(
      onTap: _openCustomerSupport,
      keyboardVisible: keyboardVisible,
    );

    return AutoTabsScaffold(
      routes: routes,
      transitionBuilder: (context, child, animation) => Stack(
        fit: StackFit.expand,
        children: [
          FadeTransition(opacity: animation, child: child),
          assistant,
        ],
      ),
      appBarBuilder: (_, tabsRouter) =>
          tabsRouter.current.name == HomeRoute.name
          ? null
          : const MainTabAppBar(),
      bottomNavigationBuilder: (context, tabsRouter) {
        if (!_initialIndexApplied) {
          _initialIndexApplied = true;
          final targetIndex = widget.initialIndex;
          if (targetIndex != null &&
              targetIndex >= 0 &&
              targetIndex < routes.length &&
              targetIndex != tabsRouter.activeIndex) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                tabsRouter.navigate(routes[targetIndex]);
              }
            });
          }
        }

        return FloatingBottomNavBar(
          currentIndex: tabsRouter.activeIndex,
          items: UserNavItem.values,
          onTap: (value) {
            if ((value == 1 || value == 2) && ApiConfig.isGuest == true) {
              SettingsHelper().showGuestDialog(context);
              return;
            }
            tabsRouter.setActiveIndex(value);
          },
          cartBadgeBuilder: (icon) {
            return BlocSelector<CartCubit, BaseState<CartStateData>, int>(
              selector: (state) => (state.data?.badgeCount ?? 0).toInt(),
              builder: (context, cartCount) {
                return Badge(
                  alignment: AlignmentDirectional.topEnd,
                  backgroundColor: context.colorScheme.error,
                  isLabelVisible: cartCount > 0,
                  largeSize: 16.r,
                  offset: Offset(6.w, -5.h),
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  label: Text(
                    cartCount > 99 ? '99+' : cartCount.toString(),
                    style: TextStyle(
                      color: AppColorScheme.light.onPrimary,
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                  child: icon,
                );
              },
            );
          },
        );
      },
    );
  }
}
