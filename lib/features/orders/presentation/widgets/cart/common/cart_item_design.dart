import 'package:bond/core/utils/price_formatter.dart';
import '../quote/quote_line_prices.dart';
import '../../confirmation/order_presentation.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/orders/data/models/request/cart_params.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_cubit.dart';
import 'package:bond/features/orders/presentation/cubit/cart/cart_state_data.dart';
import 'package:bond/features/product/presentation/widgets/product_details/quantity_design.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartItemDesign extends StatefulWidget {
  final CartItem cartItem;
  final Function(CartItem) onDelete;
  final bool quotePreviewEnabled;
  const CartItemDesign({
    super.key,
    required this.cartItem,
    required this.onDelete,
    this.quotePreviewEnabled = false,
  });
  @override
  State<CartItemDesign> createState() => _CartItemDesignState();
}

class _CartItemDesignState extends State<CartItemDesign> {
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<CartCubit, BaseState<CartStateData>>(
    builder: (context, state) {
      final c = Theme.of(context).colorScheme;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OrderSurface(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 76,
                    height: 84,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: c.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child:
                        widget
                                .cartItem
                                .productModel
                                ?.featureImage
                                ?.isNotEmpty ==
                            true
                        ? AppImage.network(
                            remoteImage:
                                widget.cartItem.productModel?.featureImage,
                            fit: BoxFit.contain,
                          )
                        : Icon(
                            Icons.shopping_bag_outlined,
                            color: c.primary,
                            size: 28,
                          ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.cartItem.productModel?.title ?? '',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                        ),
                        const SizedBox(height: 10),
                        widget.quotePreviewEnabled
                            ? QuoteLinePrices(
                                productId: widget.cartItem.productId,
                              )
                            : Text(
                                '${formatPrice(widget.cartItem.price)} ${context.localizations.egp}',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: c.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: QuantityDesign(
                  key: ValueKey('${widget.cartItem.productModel?.id}'),
                  isCart: true,
                  count: widget.cartItem.qty!.toInt(),
                  stock: widget.cartItem.stock,
                  callback: (info) {
                    if (info['count'] == 0) {
                      widget.onDelete(widget.cartItem);
                    } else {
                      context.read<CartCubit>().setQuantity(
                        productId: widget.cartItem.productId.toString(),
                        isIncrease: info['isIncrease'],
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
