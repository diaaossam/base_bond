import '../../confirmation/order_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/bloc/helper/base_state.dart';
import '../../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../../core/extensions/color_extensions.dart';
import '../../../../../../core/utils/api_config.dart';
import '../../../../../../widgets/main_widget/app_text.dart';
import '../../../../../settings/presentation/widgets/settings_helper.dart';
import '../../../cubit/cart/cart_cubit.dart';
import '../../../cubit/cart/cart_state_data.dart';
import '../../../cubit/quote/quote_cubit.dart';
import '../../../cubit/quote/quote_state_data.dart';

class QuoteCouponDesign extends StatelessWidget {
  const QuoteCouponDesign({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.all(12.w),
      child: BlocBuilder<CartCubit, BaseState<CartStateData>>(
        builder: (context, cartState) {
          final cart = context.read<CartCubit>();
          return BlocBuilder<QuoteCubit, BaseState<QuoteStateData>>(
            builder: (context, state) {
              final data = state.data!;
              final coupon = data.isCurrent ? data.quote?.coupon : null;
              return OrderSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: context.localizations.doYouHaveDiscount,
                      textSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: cart.discount,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              filled: true,
                              fillColor:
                                  context.colorScheme.surfaceContainerHighest,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 16,
                              ),
                              hintText:
                                  context.localizations.doYouHaveDiscountHint,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            if (ApiConfig.isGuest != false) {
                              SettingsHelper().showGuestDialog(context);
                              return;
                            }
                            final code = cart.discount.text.trim();
                            if (cart.couponCode == code) {
                              context.read<QuoteCubit>().retry();
                            } else {
                              cart.setQuoteCouponCode(code);
                            }
                          },
                          child: Text(context.localizations.apply),
                        ),
                        if (cart.couponCode != null)
                          IconButton(
                            tooltip: context.localizations.cancel,
                            onPressed: cart.deleteCoupon,
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    ),
                    if (coupon?.message != null)
                      AppText(
                        text: coupon!.message!,
                        textSize: 11,
                        color: coupon.valid == true
                            ? context.colorScheme.tertiary
                            : context.colorScheme.error,
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    ),
  );
}
