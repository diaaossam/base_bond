import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/dependencies/injectable_dependencies.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/utils/api_config.dart';
import '../../../settings/presentation/widgets/settings_helper.dart';
import '../../../product/data/models/response/product_model.dart';
import '../../../product/presentation/cubit/wishlist/wishlist_cubit.dart';
import '../../../product/presentation/widgets/product/products_grid_list.dart';
import '../../../product/presentation/widgets/product/product_shimmer.dart';
import '../../data/models/response/promotion_model.dart';
import '../cubit/discovery_list_cubit.dart';
import 'discovery_widgets.dart';

List<String?> promotionProductRoles(
  PromotionModel promotion, {
  String? requestedRole,
}) {
  if (promotion.type == 'direct_discount') return ['discount'];
  if (['buy_x_get_y', 'buy_x_get_y_discount'].contains(promotion.type)) {
    return [
      'buy',
      if (promotion.getSameAsBuy == false ||
          (requestedRole == 'get' && promotion.getSameAsBuy != true))
        'get',
    ];
  }
  if (promotion.type == 'spend_x_get_y') {
    return [
      null,
      if (promotion.getSameAsBuy == false ||
          (requestedRole == 'get' && promotion.getSameAsBuy != true))
        'get',
    ];
  }
  return [null];
}

class PromotionProductsSection extends StatefulWidget {
  final PromotionModel promotion;
  final String? initialRole;
  const PromotionProductsSection({
    super.key,
    required this.promotion,
    this.initialRole,
  });
  @override
  State<PromotionProductsSection> createState() =>
      _PromotionProductsSectionState();
}

class _PromotionProductsSectionState extends State<PromotionProductsSection> {
  late final PromotionProductsCubit _products;
  late final WishlistCubit _wishlist;
  String? _role;
  @override
  void initState() {
    super.initState();
    final roles = promotionProductRoles(
      widget.promotion,
      requestedRole: widget.initialRole,
    );
    _role = roles.contains(widget.initialRole)
        ? widget.initialRole
        : roles.first;
    _products = sl<PromotionProductsCubit>()
      ..select(widget.promotion.id!, _role);
    _wishlist = sl<WishlistCubit>();
  }

  @override
  void dispose() {
    _products.close();
    _wishlist.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        PromotionProductsCubit,
        BaseState<DiscoveryListData<ProductModel>>
      >(
        bloc: _products,
        builder: (context, state) => SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final role in promotionProductRoles(
                      widget.promotion,
                      requestedRole: widget.initialRole,
                    ))
                      ChoiceChip(
                        label: Text(switch (role) {
                          'buy' => context.localizations.offerBuyProducts,
                          'get' => context.localizations.offerRewardProducts,
                          'discount' =>
                            context.localizations.offerDiscountProducts,
                          _ => context.localizations.offerEligibleProducts,
                        }),
                        selected: _role == role,
                        onSelected: (_) {
                          setState(() => _role = role);
                          _products.select(widget.promotion.id!, role);
                        },
                      ),
                  ],
                ),
              ),
            ),
            if (state.isLoading)
              const SliverToBoxAdapter(child: ProductShimmer())
            else if (state.isFailure)
              SliverToBoxAdapter(
                child: DiscoveryNotice(
                  message: context.localizations.discoveryLoadFailed,
                  retry: _products.refresh,
                ),
              )
            else if (state.data!.items.isEmpty)
              SliverToBoxAdapter(
                child: DiscoveryNotice(
                  message: context.localizations.discoveryEmpty,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: ProductsGridList(
                  productList: state.data!.items,
                  isLoading: false,
                  onFavTapped: (liked, product) {
                    if (ApiConfig.isGuest == true) {
                      SettingsHelper().showGuestDialog(context);
                      return;
                    }
                    product.isAddedToFavourite = liked;
                    _wishlist.toggleWishList(productId: product.id!, liked: liked);
                  },
                ),
              ),
            SliverToBoxAdapter(
              child: DiscoveryPageFooter<ProductModel>(
                data: state.data!,
                cubit: _products,
              ),
            ),
          ],
        ),
      );
}
