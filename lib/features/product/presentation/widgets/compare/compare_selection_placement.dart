import 'package:bond/config/router/app_router.gr.dart';

/// Design-pixel gap between the comparison bar and the bottom of the safe area.
/// A negative value hides the bar so it does not cover cart, payment, or the
/// comparison screen itself.
double compareBarBottomGap(String routeName) {
  switch (routeName) {
    case CartRoute.name:
    case ProductComparisonRoute.name:
    case PaymentRoute.name:
    case SplashRoute.name:
    case LoginRoute.name:
    case RegisterRoute.name:
    case OtpRoute.name:
    case ForgotPasswordRoute.name:
    case ResetPasswordRoute.name:
      return -1;
    case ProductDetailsRoute.name:
      return 96;
    case HomeRoute.name:
    case FavouriteProductsRoute.name:
    case OrdersRoute.name:
    case SettingsRoute.name:
    case MainLayoutRoute.name:
      return 84;
    default:
      return 12;
  }
}
