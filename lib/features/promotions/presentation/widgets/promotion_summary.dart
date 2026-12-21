import 'package:flutter/material.dart';

import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../data/models/response/promotion_model.dart';
import 'discovery_visuals.dart';

enum OfferCategory {
  buy('buy_x_get_y', Color(0xFFEEEDFE), Color(0xFF3C3489), Icons.card_giftcard),
  direct(
    'direct_discount',
    Color(0xFFE1F5EE),
    Color(0xFF085041),
    Icons.percent,
  ),
  spend(
    'spend_x_get_y',
    Color(0xFFFAECE7),
    Color(0xFF712B13),
    Icons.wallet_outlined,
  ),
  rewards(
    'buy_x_get_y_discount',
    Color(0xFFFBEAF0),
    Color(0xFF72243E),
    Icons.star_outline,
  );

  const OfferCategory(this.type, this.light, this.dark, this.icon);

  final String type;
  final Color light;
  final Color dark;
  final IconData icon;

  static OfferCategory? of(PromotionModel promotion) =>
      values.where((category) => category.type == promotion.type).firstOrNull;
}

class PromotionSummary extends StatelessWidget {
  const PromotionSummary({
    super.key,
    required this.promotion,
    required this.now,
    this.details = false,
  });

  final PromotionModel promotion;
  final DateTime now;
  final bool details;

  static bool expired(PromotionModel promotion, DateTime now) =>
      promotion.endsAt?.isAfter(now) == false;

  static bool active(PromotionModel promotion, DateTime now) =>
      !expired(promotion, now) && promotion.startsAt?.isAfter(now) != true;

  @override
  Widget build(BuildContext context) {
    final l = context.localizations;
    final colors = context.colorScheme;
    final p = promotion;
    final category = OfferCategory.of(p);
    final isExpired = expired(p, now);
    final light = isExpired
        ? colors.surfaceContainerHighest
        : category?.light ?? colors.primaryContainer;
    final dark = isExpired
        ? colors.onSurface
        : category?.dark ?? colors.onPrimaryContainer;
    final tag = promotionTypeLabel(context, p.type);
    final buy = p.buyQuantity;
    final get = p.getQuantity;
    final threshold = p.spendThreshold;
    final rewardDiscount = p.getDiscountPercentage;
    final discount = p.discountPercentage;
    final amount = p.discountAmount;
    final free =
        buy != null &&
        get != null &&
        (rewardDiscount == 100 ||
            (category == OfferCategory.buy && rewardDiscount == null));
    final percent = discount ?? rewardDiscount;
    final reward = percent != null
        ? discoveryPercent(context, percent)
        : amount != null
        ? discoveryMoney(context, amount)
        : null;
    final value = free
        ? l.offerBuyFreeValue(
            discoveryNumber(context, buy),
            discoveryNumber(context, get),
          )
        : percent != null
        ? l.offerDiscountValue(discoveryPercent(context, percent))
        : amount != null
        ? l.offerMoneyOff(discoveryMoney(context, amount))
        : null;

    String? copy(String? input) =>
        input?.trim().isNotEmpty == true ? input!.trim() : null;
    bool same(String? a, String? b) => a?.toLowerCase() == b?.toLowerCase();
    final name = copy(p.title);
    final description = copy(p.description);
    final rule = copy(p.rule);
    final fallback = free
        ? l.offerBuyFreeTitle(
            discoveryNumber(context, buy),
            discoveryNumber(context, get),
          )
        : threshold != null
        ? l.offerSpendTitle(discoveryMoney(context, threshold))
        : buy != null && rewardDiscount != null
        ? l.offerBuyRewardTitle(
            discoveryNumber(context, buy),
            discoveryPercent(context, rewardDiscount),
          )
        : reward != null
        ? l.offerSaveValue(reward)
        : !same(rule, value) && !same(rule, name)
        ? rule
        : null;
    final title =
        name == null ||
            description == null ||
            same(name, description) ||
            same(name, value)
        ? fallback ?? name ?? value ?? tag
        : name;
    final distinctValue = same(value, title) ? null : value;
    final seen = {
      title.toLowerCase(),
      distinctValue?.toLowerCase(),
      tag.toLowerCase(),
    };
    final secondary = [
      if (!same(name, description)) description,
      if (details) rule,
    ].whereType<String>().where((line) => seen.add(line.toLowerCase()));
    final expiry = p.endsAt;
    final starts = p.startsAt;
    final days = expiry == null
        ? 0
        : (expiry.difference(now).inMilliseconds / Duration.millisecondsPerDay)
              .ceil()
              .clamp(1, 365);
    final upcoming = starts?.isAfter(now) == true && !isExpired;
    final soon =
        expiry != null &&
        active(p, now) &&
        expiry.difference(now) <= const Duration(days: 3);
    String date(DateTime time) =>
        MaterialLocalizations.of(context).formatMediumDate(time.toLocal());
    final helper = upcoming
        ? l.offerStartsDate(date(starts!))
        : soon
        ? l.offerEndsSoon(days)
        : threshold != null && !details && !isExpired
        ? l.offerMinimum(discoveryMoney(context, threshold))
        : expiry == null
        ? null
        : l.offerUntilDate(date(expiry));
    final helperColor = soon
        ? colors.brightness == Brightness.dark
              ? const Color(0xFFFFCC80)
              : const Color(0xFF854407)
        : colors.onSurface.withValues(alpha: 0.75);
    final bidi = RegExp(r'^[^\p{L}]*[\u0600-\u06ff]', unicode: true);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Opacity(
          opacity: isExpired ? 0.55 : 1,
          child: SizedBox(
            width: 80,
            child: DiscoveryImage(
              image: isExpired ? null : p.image,
              height: 80,
              fit: BoxFit.contain,
              radius: 12,
              icon: category?.icon ?? Icons.local_offer_outlined,
              fill: light,
              ink: dark,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isExpired || !same(tag, title))
                DiscoveryPill(
                  label: isExpired ? l.offerExpired : tag,
                  fill: light,
                  ink: dark,
                ),
              AppText(
                text: title,
                textSize: details ? 16 : 12,
                fontWeight: FontWeight.w600,
                maxLines: details ? 3 : 1,
              ),
              if (distinctValue != null) ...[
                const SizedBox(height: 2),
                DiscoveryPill(
                  label: distinctValue,
                  fill: isExpired ? light : dark,
                  ink: isExpired ? dark : Colors.white,
                  size: 11,
                ),
              ],
              if (helper != null) ...[
                const SizedBox(height: 3),
                AppText(
                  text: helper,
                  textSize: 11,
                  maxLines: 1,
                  color: helperColor,
                  fontWeight: soon ? FontWeight.w600 : FontWeight.w500,
                ),
              ],
              for (final line in secondary) ...[
                const SizedBox(height: 3),
                Directionality(
                  textDirection: bidi.hasMatch(line)
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: AppText(
                    text: line,
                    textSize: 12,
                    maxLines: details ? null : 1,
                    color: colors.onSurface.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
