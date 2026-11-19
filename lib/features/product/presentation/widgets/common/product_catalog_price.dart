import 'package:bond/core/utils/price_formatter.dart';
import 'package:auto_route/auto_route.dart';
import '../../../../promotions/presentation/promotion_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../widgets/main_widget/app_text.dart';
import '../../../data/models/response/product_model.dart';

// Catalog presentation only. These amounts must never update cart pricing.
class ProductCatalogPrice extends StatelessWidget {
  final ProductModel product;
  final double textSize;
  final double referenceTextSize;
  final int decimalPlaces;
  final Color? color;
  final Color? referenceColor;
  final bool showLegacyReference;

  const ProductCatalogPrice({
    super.key,
    required this.product,
    this.textSize = 12,
    this.referenceTextSize = 10,
    this.decimalPlaces = 1,
    this.color,
    this.referenceColor,
    this.showLegacyReference = true,
  });

  @override
  Widget build(BuildContext context) {
    final promotional = product.promoPrice != null;
    final current = product.promoPrice ?? product.salePrice;
    final reference = promotional
        ? product.salePrice != null && product.salePrice! > product.promoPrice!
              ? product.salePrice
              : null
        : showLegacyReference &&
              product.oldPrice != null &&
              product.oldPrice != 0
        ? product.oldPrice
        : null;
    final currency = context.localizations.egp;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(
            key: const ValueKey('catalog-current-price'),
            text:
                '${formatPrice(current, minimumFractionDigits: promotional ? 2 : decimalPlaces)} $currency',
            textSize: textSize,
            fontWeight: FontWeight.w700,
            color: color ?? context.colorScheme.primary,
            maxLines: 1,
          ),
          if (reference != null) ...[
            SizedBox(width: 8.w),
            AppText(
              key: const ValueKey('catalog-reference-price'),
              text:
                  '${formatPrice(reference, minimumFractionDigits: promotional ? 2 : 0)} $currency',
              textSize: referenceTextSize,
              fontWeight: FontWeight.w500,
              color: referenceColor ?? context.colorScheme.shadow,
              textDecoration: TextDecoration.lineThrough,
              maxLines: 1,
            ),
          ],
        ],
      ),
    );
  }
}

class ProductPromotionLabels extends StatelessWidget {
  final ProductModel product;
  final bool compact;

  const ProductPromotionLabels({
    super.key,
    required this.product,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final offers = product.promotions.where(
      (offer) => offer.label?.trim().isNotEmpty == true,
    );
    if (offers.isEmpty) return const SizedBox.shrink();
    final chips = offers.map((offer) {
      final destination = promotionDestination(id: offer.id, type: offer.type);
      return Tooltip(
        message: offer.label!,
        child: Semantics(
          button: destination != null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: destination == null
                ? null
                : () => context.router.push(destination),
            child: Container(
              constraints: BoxConstraints(maxWidth: compact ? 110.w : 260.w),
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: context.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: context.colorScheme.secondary.withValues(alpha: 0.4),
                ),
              ),
              child: AppText(
                text: offer.label!,
                textSize: compact ? 8 : 10,
                fontWeight: FontWeight.w600,
                color: context.colorScheme.onSecondaryContainer,
                maxLines: compact ? 1 : 2,
              ),
            ),
          ),
        ),
      );
    }).toList();
    if (!compact) return Wrap(spacing: 6.w, runSpacing: 6.h, children: chips);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) SizedBox(width: 4.w),
            chips[i],
          ],
        ],
      ),
    );
  }
}
