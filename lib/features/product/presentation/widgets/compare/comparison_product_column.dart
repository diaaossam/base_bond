import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_constant.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/product/presentation/widgets/common/product_catalog_price.dart';
import 'package:bond/features/product/presentation/widgets/product/like_button.dart';
import 'package:bond/features/product/presentation/widgets/product_details/quantity_design.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/bloc/helper/base_state.dart';

class ComparisonProductColumn extends StatelessWidget {
  const ComparisonProductColumn({
    super.key,
    required this.product,
    required this.onRemove,
  });

  final ProductModel product;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final l10n = context.localizations;
    final stock = num.tryParse(product.currentStock ?? '') ?? 0;
    final inStock = stock > 0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 88.h,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => context.router.push(
                      ProductDetailsRoute(product: product),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child:
                            product.featureImage == null ||
                                product.featureImage!.trim().isEmpty
                            ? AppImage.asset(
                                Assets.images.logo.path,
                                fit: BoxFit.contain,
                              )
                            : AppImage.network(
                                remoteImage: product.featureImage!,
                                fit: BoxFit.contain,
                              ),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 4.h,
                  end: 4.w,
                  child: Material(
                    color: scheme.surface,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onRemove,
                      child: Tooltip(
                        message: context.localizations.compareRemove,
                        child: Padding(
                          padding: EdgeInsets.all(4.w),
                          child: Icon(Icons.close, size: 14.sp),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          SizedBox(
            height: 36.h,
            child: AppText(
              text: product.title ?? '',
              textSize: 11,
              maxLines: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          ProductCatalogPrice(
            product: product,
            textSize: 11,
            referenceTextSize: 9,
          ),
          SizedBox(height: 6.h),
          ProductPromotionLabels(product: product, compact: true),
          SizedBox(height: 6.h),
          AppText(
            text: inStock ? l10n.available : l10n.notAvailable,
            textSize: 10,
            fontWeight: FontWeight.w600,
            color: inStock ? Colors.green : scheme.error,
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(child: _CartAction(product: product)),
              SizedBox(width: 4.w),
              LikeButtonDesign(
                productId: product.id,
                isLiked: product.isAddedToFavourite == true,
                size: 26,
                padding: 2,
                onTapped: (liked) => _toggleWishlist(context, liked),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _toggleWishlist(BuildContext context, bool liked) {
    if (ApiConfig.isGuest == true) {
      SettingsHelper().showGuestDialog(context);
      return;
    }
    product.isAddedToFavourite = liked;
    context.read<WishlistCubit>().toggleWishList(productId: product.id ?? 0, liked: liked);
  }
}

class _CartAction extends StatelessWidget {
  const _CartAction({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, BaseState<CartStateData>>(
      builder: (context, state) {
        final matches = (state.data?.cartList ?? []).where(
          (item) => item.productId.toString() == product.id.toString(),
        );
        final cartItem = matches.isEmpty ? null : matches.first;
        if (cartItem != null) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: QuantityDesign(
              isCart: true,
              isActive: (cartItem.qty ?? 0) > 0,
              count: cartItem.qty?.toInt() ?? 1,
              stock: cartItem.stock,
              callback: (info) {
                if (info['isIncrease'] == false && info['count'] == 0) {
                  context.read<CartCubit>().deleteItemFromCart(
                    id: product.id.toString(),
                  );
                  return;
                }
                context.read<CartCubit>().setQuantity(
                  productId: product.id.toString(),
                  isIncrease: info['isIncrease'] as bool,
                );
              },
            ),
          );
        }
        return GestureDetector(
          onTap: () => _add(context),
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 6.h),
            decoration: BoxDecoration(
              color: context.colorScheme.primary,
              borderRadius: BorderRadius.circular(8.r),
            ),
            alignment: Alignment.center,
            child: AppText(
              text: context.localizations.addToCart,
              color: context.colorScheme.onPrimary,
              textSize: 9,
              fontWeight: FontWeight.w700,
              maxLines: 1,
            ),
          ),
        );
      },
    );
  }

  void _add(BuildContext context) {
    if (ApiConfig.isGuest == true) {
      SettingsHelper().showGuestDialog(context);
      return;
    }
    final stock = num.tryParse(product.currentStock ?? '') ?? 0;
    if (stock <= 0) {
      AppConstant.showCustomSnakeBar(
        context,
        context.localizations.notifyWhenAvailable,
        false,
      );
      return;
    }
    context.read<CartCubit>().addToCart(
      CartItem(
        productId: product.id,
        qty: 1,
        price: product.salePrice ?? 0,
        stock: stock,
        currentItemPrice: product.salePrice ?? 0,
        productModel: product,
      ),
    );
    AppConstant.showCustomSnakeBar(
      context,
      context.localizations.productAddedToCartSuccess,
      true,
    );
  }
}
