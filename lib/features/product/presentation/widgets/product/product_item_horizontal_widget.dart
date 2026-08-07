import 'package:auto_route/auto_route.dart';
import 'package:bond/config/theme/color_scheme.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/core/utils/app_constant.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/design/pressable_scale.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../config/router/app_router.gr.dart';
import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../widgets/image_picker/app_image.dart';
import '../../../../../widgets/main_widget/app_text.dart';
import '../../../data/models/response/product_model.dart';
import '../product_details/quantity_design.dart';
import 'like_button.dart';

class ProductItemHorizontalWidget extends StatefulWidget {
  final ProductModel product;
  final int index;
  final double? width;
  final bool isLiked;
  final Function(bool) onFavTapped;
  final EdgeInsetsGeometry? margin;

  const ProductItemHorizontalWidget({
    super.key,
    required this.product,
    required this.index,
    this.width,
    required this.isLiked,
    required this.onFavTapped,
    this.margin,
  });

  @override
  State<ProductItemHorizontalWidget> createState() =>
      _ProductItemHorizontalWidgetState();
}

class _ProductItemHorizontalWidgetState
    extends State<ProductItemHorizontalWidget> {
  void _onQuickAddToCart(BuildContext context) {
    if (ApiConfig.isGuest == true) {
      SettingsHelper().showGuestDialog(context);
      return;
    }
    final stock = num.tryParse(widget.product.currentStock ?? '0') ?? 0;
    if (stock <= 0) {
      AppConstant.showCustomSnakeBar(
        context,
        context.localizations.notifyWhenAvailable,
        false,
      );
      return;
    }
    final cartItem = CartItem(
      productId: widget.product.id,
      qty: 1,
      price: widget.product.salePrice ?? 0,
      stock: stock,
      currentItemPrice: widget.product.salePrice ?? 0,
      productModel: widget.product,
    );
    context.read<CartCubit>().addToCart(cartItem);
    AppConstant.showCustomSnakeBar(
      context,
      context.localizations.productAddedToCartSuccess,
      true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return PressableScale(
      onTap: () =>
          context.router.push(ProductDetailsRoute(product: widget.product)),
      child: Container(
        width: widget.width ?? 148.w,
        margin: widget.margin ?? EdgeInsets.only(right: 10.w),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: scheme.outline.withValues(alpha: 0.55),
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16.r),
                      ),
                      child: ColoredBox(
                        color: scheme.surfaceContainerHighest,
                        child: widget.product.featureImage == null ||
                                widget.product.featureImage!.isEmpty
                            ? AppImage.asset(
                                Assets.images.logo.path,
                                fit: BoxFit.contain,
                                width: double.infinity,
                                height: double.infinity,
                              )
                            : AppImage.network(
                                remoteImage:
                                    widget.product.featureImage ?? '',
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: 6.h,
                    end: 6.w,
                    child: LikeButtonDesign(
                      onTapped: widget.onFavTapped,
                      isLiked: widget.isLiked,
                      size: 28,
                      padding: 5,
                      showBorder: true,
                    ),
                  ),
                  if (widget.product.discountPercentage != null &&
                      widget.product.discountPercentage != 0)
                    PositionedDirectional(
                      top: 6.h,
                      start: 6.w,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AppImage.asset(
                            Assets.images.badgeRed.path,
                            size: 32.r,
                          ),
                          AppText(
                            text:
                                "- ${widget.product.discountPercentage.toString()} %",
                            textSize: 7,
                            align: TextAlign.center,
                            color: AppColorScheme.light.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: EdgeInsets.fromLTRB(8.w, 6.h, 8.w, 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: widget.product.title ?? '',
                      textSize: 10,
                      maxLines: 2,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Flexible(
                          child: AppText(
                            text:
                                '${widget.product.salePrice?.toStringAsFixed(1) ?? '0'} ${context.localizations.egp}',
                            textSize: 11,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                            maxLines: 1,
                          ),
                        ),
                        if (widget.product.oldPrice != null &&
                            widget.product.oldPrice != 0) ...[
                          SizedBox(width: 4.w),
                          Flexible(
                            child: AppText(
                              text:
                                  '${widget.product.oldPrice?.toStringAsFixed(0) ?? '0'} ${context.localizations.egp}',
                              textSize: 8,
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurfaceVariant,
                              textDecoration: TextDecoration.lineThrough,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Spacer(),
                    BlocBuilder<CartCubit, BaseState<CartStateData>>(
                      builder: (context, cartState) {
                        final cartList = cartState.data?.cartList ?? [];
                        final matches = cartList.where(
                          (item) =>
                              item.productId.toString() ==
                              widget.product.id.toString(),
                        );
                        final cartItem =
                            matches.isEmpty ? null : matches.first;
                        final isInCart = cartItem != null;

                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          ),
                          child: isInCart
                              ? QuantityDesign(
                                  key: ValueKey(
                                    'qty_${widget.product.id}',
                                  ),
                                  isCart: true,
                                  isActive: (cartItem.qty ?? 0) > 0,
                                  count: cartItem.qty?.toInt() ?? 1,
                                  stock: cartItem.stock,
                                  callback: (info) {
                                    if (info['isIncrease'] == false &&
                                        info['count'] == 0) {
                                      context
                                          .read<CartCubit>()
                                          .deleteItemFromCart(
                                            id: widget.product.id
                                                .toString(),
                                          );
                                      return;
                                    }
                                    context.read<CartCubit>().setQuantity(
                                          productId:
                                              widget.product.id.toString(),
                                          isIncrease:
                                              info['isIncrease'] as bool,
                                        );
                                  },
                                )
                              : GestureDetector(
                                  key: const ValueKey('add_to_cart'),
                                  onTap: () => _onQuickAddToCart(context),
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primary,
                                      borderRadius:
                                          BorderRadius.circular(10.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: scheme.primary
                                              .withValues(alpha: 0.22),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: AppText(
                                        text: context
                                            .localizations.addToCart,
                                        color: scheme.onPrimary,
                                        textSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
