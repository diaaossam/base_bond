import 'package:auto_route/auto_route.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/main/data/models/nav_enum.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../config/router/app_router.gr.dart';
import '../../../../core/extensions/app_localizations_extension.dart';

@RoutePage()
class MainLayoutScreen extends StatefulWidget {
  final int? initialIndex;

  const MainLayoutScreen({super.key, this.initialIndex});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  bool _initialIndexApplied = false;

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

  @override
  Widget build(BuildContext context) {
    final routes = _buildRoutes(context);
    return AutoTabsScaffold(
      routes: routes,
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
        return BottomNavigationBar(
          onTap: (value) {
            if ((value == 1 || value == 2) && ApiConfig.isGuest == true) {
              SettingsHelper().showGuestDialog(context);
              return;
            }
            tabsRouter.setActiveIndex(value);
          },
          currentIndex: tabsRouter.activeIndex,
          elevation: 10,
          unselectedItemColor: context.colorScheme.shadow,
          showUnselectedLabels: true,
          showSelectedLabels: true,
          items: UserNavItem.values.asMap().entries.map((entry) {
            final e = entry.value;
            return BottomNavigationBarItem(
              label: e.title,
              activeIcon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20.w,
                    height: 3.h,
                    color: context.colorScheme.primary,
                  ),
                  SizedBox(height: 4.h),
                  _NavBarIcon(item: e, isActive: true),
                ],
              ),
              icon: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20.w,
                    height: 1.h,
                    color: Colors.transparent,
                  ),
                  SizedBox(height: 4.h),
                  _NavBarIcon(item: e, isActive: false),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _NavBarIcon extends StatelessWidget {
  final UserNavItem item;
  final bool isActive;

  const _NavBarIcon({required this.item, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? context.colorScheme.primary
        : context.colorScheme.shadow;

    final icon = AppImage.asset(
      isActive ? item.activeIcon : item.inActiveIcon,
      color: color,
    );

    if (item != UserNavItem.cart) return icon;

    return BlocSelector<CartCubit, BaseState<CartStateData>, int>(
      selector: (state) => (state.data?.totalCount ?? 0).toInt(),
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
              color: Colors.white,
              fontSize: 9.sp,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
          child: icon,
        );
      },
    );
  }
}
