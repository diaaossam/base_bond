import '../../../../gen/assets.gen.dart';
import '../../../../generated/l10n.dart';

enum UserNavItem {
  home,
  favourite,
  orders,
  cart,
  more;

  String get title => switch (this) {
    UserNavItem.home => S.current.home,
    UserNavItem.favourite => S.current.favorites,
    UserNavItem.orders => S.current.orders,
    UserNavItem.cart => S.current.cart,
    UserNavItem.more => S.current.more,
  };

  String? iconAsset({required bool isActive}) => switch (this) {
    UserNavItem.home =>
      isActive ? Assets.icons.homeActive : Assets.icons.homeInactive,
    UserNavItem.favourite => Assets.icons.heart2,
    UserNavItem.orders => Assets.icons.myOrders,
    UserNavItem.cart => Assets.icons.shoppingCart,
    UserNavItem.more => null,
  };
}
