import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/product/data/models/response/product_model.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../common/product_catalog_price.dart';

class ProductPriceSection extends StatelessWidget {
  final ProductModel product;

  const ProductPriceSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final legacyDiscount =
        product.promoPrice == null &&
        product.discountPercentage != null &&
        product.discountPercentage! > 0;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: context.colorScheme.primaryContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: context.colorScheme.primaryContainer.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ProductCatalogPrice(
                  product: product,
                  textSize: 16,
                  referenceTextSize: 12,
                  decimalPlaces: 0,
                  showLegacyReference: legacyDiscount,
                ),
              ),
              if (legacyDiscount)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: context.colorScheme.error,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        text: context.localizations.discount,
                        textSize: 10,
                        fontWeight: FontWeight.w600,
                        color: context.colorScheme.onError,
                      ),
                      SizedBox(height: 2.h),
                      AppText(
                        text: '${product.discountPercentage!.toStringAsFixed(0)}%',
                        textSize: 14,
                        fontWeight: FontWeight.w800,
                        color: context.colorScheme.onError,
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (product.promotions.any(
            (offer) => offer.label?.trim().isNotEmpty == true,
          )) ...[
            SizedBox(height: 8.h),
            ProductPromotionLabels(product: product),
          ],
        ],
      ),
    );
  }
}
