import 'package:flutter/material.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../data/models/response/promotion_model.dart';

class PromotionConditions extends StatelessWidget {
  final PromotionModel promotion;
  const PromotionConditions({super.key, required this.promotion});
  @override
  Widget build(BuildContext context) {
    final l = context.localizations;
    final p = promotion;
    final fields = <(String, Object?)>[
      (l.offerBuyQuantity, p.buyQuantity),
      (l.offerGetQuantity, p.getQuantity),
      (
        l.offerRewardDiscount,
        p.getDiscountPercentage == null ? null : '${p.getDiscountPercentage}%',
      ),
      (
        l.offerSpendThreshold,
        p.spendThreshold == null ? null : '${p.spendThreshold} ${l.egp}',
      ),
      (
        l.offerDiscountAmount,
        p.discountAmount == null ? null : '${p.discountAmount} ${l.egp}',
      ),
      (
        l.offerDiscountPercentage,
        p.discountPercentage == null ? null : '${p.discountPercentage}%',
      ),
      (
        l.offerSameProducts,
        p.getSameAsBuy == null
            ? null
            : p.getSameAsBuy!
            ? l.discoveryYes
            : l.discoveryNo,
      ),
      (
        l.offerAllProducts,
        p.appliesToAll == null
            ? null
            : p.appliesToAll!
            ? l.discoveryYes
            : l.discoveryNo,
      ),
      (l.offerOrderLimit, p.maxApplicationsPerOrder),
      (l.offerCustomerLimit, p.perCustomerLimit),
      (
        l.offerExclusive,
        p.isExclusive == null
            ? null
            : p.isExclusive!
            ? l.discoveryYes
            : l.discoveryNo,
      ),
      (
        l.offerCoupons,
        p.combinableWithCoupons == null
            ? null
            : p.combinableWithCoupons!
            ? l.discoveryYes
            : l.discoveryNo,
      ),
      (
        l.offerStarts,
        p.startsAt == null
            ? null
            : MaterialLocalizations.of(
                context,
              ).formatMediumDate(p.startsAt!.toLocal()),
      ),
      (
        l.offerEnds,
        p.endsAt == null
            ? null
            : MaterialLocalizations.of(
                context,
              ).formatMediumDate(p.endsAt!.toLocal()),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              text: l.offerConditions,
              textSize: 16,
              fontWeight: FontWeight.w700,
            ),
            for (final (label, value) in fields)
              if (value != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: AppText(text: '$label: $value', textSize: 12),
                ),
          ],
        ),
      ),
    );
  }
}
