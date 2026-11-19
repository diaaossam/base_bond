import '../../confirmation/order_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/bloc/helper/base_state.dart';
import '../../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../../core/extensions/color_extensions.dart';
import '../../../../../../widgets/main_widget/app_text.dart';
import '../../../cubit/quote/quote_cubit.dart';
import '../../../cubit/quote/quote_state_data.dart';
import 'promotion_hints.dart';

class QuotePriceCartDesign extends StatelessWidget {
  const QuotePriceCartDesign({super.key});

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<QuoteCubit, BaseState<QuoteStateData>>(
    builder: (context, state) {
      final data = state.data!;
      final quote = data.quote;
      final localizations = context.localizations;
      final message = switch (data.phase) {
        QuotePhase.guest => localizations.quoteGuest,
        QuotePhase.unsupported => localizations.quotePickupUnsupported,
        QuotePhase.rateLimited => localizations.quoteRateLimited,
        QuotePhase.failure =>
          data.failure?.statusCode == 401
              ? localizations.quoteGuest
              : data.failure?.statusCode == 0 || data.failure == null
              ? localizations.quoteFailure
              : data.failure!.message,
        _ => null,
      };
      return SliverToBoxAdapter(
        child: OrderSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OrderSectionHeading(
                icon: Icons.receipt_long_outlined,
                title: localizations.invoice,
                subtitle: localizations.checkoutInternalPreview,
              ),
              const SizedBox(height: 16),
              if (data.isUpdating) ...[
                SizedBox(height: 8.h),
                const LinearProgressIndicator(minHeight: 2),
                AppText(text: localizations.quoteUpdating, textSize: 10),
              ],
              if (data.isStale)
                AppText(
                  text: localizations.quoteStale,
                  textSize: 11,
                  color: context.colorScheme.error,
                ),
              if (message != null)
                Row(
                  children: [
                    Expanded(child: AppText(text: message, textSize: 11)),
                    if ([
                          QuotePhase.failure,
                          QuotePhase.rateLimited,
                        ].contains(data.phase) &&
                        data.failure?.statusCode != 401)
                      IconButton(
                        tooltip: localizations.quoteRetry,
                        onPressed: data.retryAt == null
                            ? context.read<QuoteCubit>().retry
                            : null,
                        icon: const Icon(Icons.refresh),
                      ),
                  ],
                ),
              if (quote != null)
                Opacity(
                  opacity: data.isCurrent ? 1 : 0.55,
                  child: Column(
                    children: [
                      _QuoteAmountRow(
                        label: localizations.quoteSubtotal,
                        amount: quote.subtotal,
                      ),
                      if (quote.promotionDiscountAmount != 0)
                        _QuoteAmountRow(
                          label: localizations.quotePromotionDiscount,
                          amount: quote.promotionDiscountAmount,
                          discount: true,
                        ),
                      if (quote.couponDiscountAmount != 0)
                        _QuoteAmountRow(
                          label: localizations.quoteCouponDiscount,
                          amount: quote.couponDiscountAmount,
                          discount: true,
                        ),
                      if (data.input?.params.addressId != null)
                        _QuoteAmountRow(
                          label: localizations.shippingCost,
                          amount: quote.shippingPrice,
                        )
                      else
                        AppText(
                          text: localizations.quoteAddressNeeded,
                          textSize: 11,
                        ),
                      const Divider(),
                      _QuoteAmountRow(
                        label: localizations.totalPrice,
                        amount: quote.total,
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              if (data.isCurrent) ...[
                for (final promotion in quote!.promotions)
                  AppText(
                    text:
                        '${promotion.title ?? ''}: ${promotion.discountAmount ?? ''} ${localizations.egp}',
                    textSize: 10,
                  ),
                PromotionHints(hints: quote.hints),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _QuoteAmountRow extends StatelessWidget {
  final String label;
  final num amount;
  final bool discount;
  final bool isTotal;
  const _QuoteAmountRow({
    required this.label,
    required this.amount,
    this.discount = false,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colorScheme;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: isTotal
          ? const EdgeInsets.all(16)
          : const EdgeInsets.symmetric(vertical: 6),
      decoration: isTotal
          ? BoxDecoration(
              color: c.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            )
          : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelWidget = Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isTotal ? c.onPrimaryContainer : c.onSurfaceVariant,
            ),
          );
          final valueWidget = Text(
            '${discount ? '- ' : ''}$amount ${context.localizations.egp}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: isTotal ? 21 : 15,
              fontWeight: FontWeight.w700,
              color: isTotal
                  ? c.onPrimaryContainer
                  : discount
                  ? c.tertiary
                  : c.onSurface,
            ),
          );
          return constraints.maxWidth < 230 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.4
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelWidget,
                    const SizedBox(height: 6),
                    valueWidget,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: labelWidget),
                    const SizedBox(width: 16),
                    Flexible(child: valueWidget),
                  ],
                );
        },
      ),
    );
  }
}
