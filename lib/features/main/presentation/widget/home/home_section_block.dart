import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/main/data/models/home_section_model.dart';
import 'package:bond/features/product/presentation/widgets/product/product_horizontal_list.dart';
import 'package:bond/features/product/presentation/widgets/product_details/product_brand_card.dart';
import 'package:bond/features/promotions/data/models/response/bundle_model.dart';
import 'package:bond/features/promotions/presentation/widgets/discovery_widgets.dart';
import 'package:bond/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeSectionBlock extends StatelessWidget {
  const HomeSectionBlock({super.key, required this.section});

  final HomeSectionModel section;

  @override
  Widget build(BuildContext context) {
    final title = section.displayTitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          actionText: section.canOpenAll ? context.localizations.seeAll : null,
          onActionTap: section.canOpenAll
              ? () => context.router.push(
                  HomeSectionItemsRoute(
                    sectionId: section.id!,
                    title: title,
                    itemType: section.itemType!,
                  ),
                )
              : null,
        ),
        SizedBox(height: 6.h),
        if (section.isProduct)
          ProductHorizontalList(products: section.products, maxItems: 6)
        else if (section.isBundle)
          _HomeBundlePreview(bundles: section.bundles)
        else if (section.isBrand)
          _HomeBrandPreview(section: section),
        SizedBox(height: 8.h),
      ],
    );
  }
}

class _HomeBundlePreview extends StatelessWidget {
  const _HomeBundlePreview({required this.bundles});

  final List<BundleModel> bundles;

  @override
  Widget build(BuildContext context) {
    final visible = bundles.take(6).toList();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          for (final bundle in visible) ...[
            BundleCard(
              bundle: bundle,
              onDetails: () {
                final id = bundle.id;
                if (id == null || id <= 0) return;
                context.router.push(BundleDetailsRoute(bundleId: id));
              },
            ),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}

class _HomeBrandPreview extends StatelessWidget {
  const _HomeBrandPreview({required this.section});

  final HomeSectionModel section;

  @override
  Widget build(BuildContext context) {
    final brands = section.brands.take(6);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          for (final brand in brands) ...[
            ProductBrandCard(
              name: brand.title?.trim() ?? '',
              logoUrl: brand.image?.trim() ?? '',
              brandId: brand.id,
            ),
            SizedBox(height: 8.h),
          ],
        ],
      ),
    );
  }
}
