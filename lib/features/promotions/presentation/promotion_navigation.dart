import 'package:auto_route/auto_route.dart';
import '../../../config/environment/environment_helper.dart';
import '../../../config/router/app_router.gr.dart';

class PromotionsPreviewGuard extends AutoRouteGuard {
  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) =>
      resolver.next(Environment.quotePreviewEnabled);
}

PageRouteInfo? promotionDestination({required num? id, required String? type}) {
  if (!Environment.quotePreviewEnabled ||
      id == null ||
      !id.isFinite ||
      id < 1 ||
      id != id.toInt()) {
    return null;
  }
  return switch (type) {
    'bundle' => BundleDetailsRoute(bundleId: id),
    'buy_x_get_y' ||
    'buy_x_get_y_discount' ||
    'spend_x_get_y' ||
    'direct_discount' => PromotionDetailsRoute(promotionId: id),
    _ => null,
  };
}

PageRouteInfo? hintDestination({required num? id, required String? type}) {
  if (!Environment.quotePreviewEnabled ||
      id == null ||
      !id.isFinite ||
      id < 1 ||
      id != id.toInt()) {
    return null;
  }
  return switch (type) {
    'add_buy_items' => PromotionDetailsRoute(
      promotionId: id,
      initialRole: 'buy',
    ),
    'add_get_items' => PromotionDetailsRoute(
      promotionId: id,
      initialRole: 'get',
    ),
    'spend_more' => PromotionDetailsRoute(promotionId: id),
    _ => null,
  };
}
