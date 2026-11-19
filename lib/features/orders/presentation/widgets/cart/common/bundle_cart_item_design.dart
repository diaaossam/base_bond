import '../../confirmation/order_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../../core/extensions/color_extensions.dart';
import '../../../../../../widgets/image_picker/app_image.dart';
import '../../../../../../widgets/main_widget/app_text.dart';
import '../../../../data/models/request/bundle_cart_item.dart';

class BundleCartItemDesign extends StatelessWidget {
  final BundleCartItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;
  final Widget? pricing;
  final bool showReferencePrice;

  const BundleCartItemDesign({
    super.key,
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
    this.pricing,
    this.showReferencePrice = true,
  });

  @override
  Widget build(BuildContext context) {
    final bundle = item.snapshot;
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: bundle.image?.isNotEmpty == true
                      ? AppImage.network(
                          remoteImage: bundle.image,
                          width: 64.w,
                          height: 64.w,
                          fit: BoxFit.cover,
                        )
                      : SizedBox(
                          width: 64.w,
                          height: 64.w,
                          child: Icon(
                            Icons.inventory_2_outlined,
                            color: context.colorScheme.primary,
                          ),
                        ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: context.localizations.bundle,
                        textSize: 10,
                        color: context.colorScheme.tertiary,
                      ),
                      AppText(
                        text: bundle.title ?? context.localizations.bundle,
                        textSize: 14,
                        fontWeight: FontWeight.w700,
                        maxLines: 2,
                      ),
                      for (final component in bundle.components)
                        AppText(
                          text:
                              '${component.title ?? component.sku ?? ''} × ${component.quantity ?? 0}',
                          textSize: 10,
                          maxLines: 2,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.localizations.delete,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            if (pricing != null) pricing!,
            if (showReferencePrice && bundle.price != null)
              AppText(
                text:
                    '${context.localizations.bundleReferencePrice}: ${bundle.price!.toStringAsFixed(2)} ${context.localizations.egp}',
                textSize: 11,
                color: context.colorScheme.tertiary,
              ),
            if (bundle.availableUnits != null)
              AppText(
                text:
                    '${context.localizations.bundleAvailability}: ${bundle.availableUnits}',
                textSize: 10,
              ),
            AppText(
              text: context.localizations.bundleSnapshotNotice,
              textSize: 10,
              color: context.colorScheme.onSurfaceVariant,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: context.localizations.bundleDecrease,
                  onPressed: onDecrease,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Semantics(
                  label: context.localizations.bundleQuantity,
                  child: AppText(
                    text: '${item.quantity}',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  tooltip: context.localizations.bundleIncrease,
                  onPressed: item.allowsQuantity(item.quantity + 1)
                      ? onIncrease
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
