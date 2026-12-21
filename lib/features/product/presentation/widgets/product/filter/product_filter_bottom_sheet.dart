import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:flutter/material.dart';

import 'active_substances_filter_section.dart';
import 'brand_filter_section.dart';
import 'category_filter_section.dart';
import 'child_category_filter_section.dart';
import 'filter_header.dart';
import 'filter_section_title.dart';
import 'price_range_filter_section.dart';
import 'special_filters_section.dart';

class ProductFilterBottomSheet extends StatefulWidget {
  const ProductFilterBottomSheet({
    super.key,
    required this.initialParams,
    required this.navigationParams,
    required this.onApplyFilter,
  });

  final ProductParams initialParams;
  final ProductParams navigationParams;
  final ValueChanged<ProductParams> onApplyFilter;

  static Future<void> show(
    BuildContext context, {
    required ProductParams initialParams,
    required ProductParams navigationParams,
    required ValueChanged<ProductParams> onApplyFilter,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => ProductFilterBottomSheet(
      initialParams: initialParams,
      navigationParams: navigationParams,
      onApplyFilter: onApplyFilter,
    ),
  );

  @override
  State<ProductFilterBottomSheet> createState() =>
      _ProductFilterBottomSheetState();
}

class _ProductFilterBottomSheetState extends State<ProductFilterBottomSheet> {
  late ProductParams _draft = widget.initialParams;
  late final _from = TextEditingController(text: _draft.priceFrom?.toString());
  late final _to = TextEditingController(text: _draft.priceTo?.toString());
  bool _invalidPrice = false;

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  String _priceText(TextEditingController controller) => controller.text
      .trim()
      .replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
        final code = match.group(0)!.codeUnitAt(0);
        return (code - (code >= 0x06f0 ? 0x06f0 : 0x0660)).toString();
      })
      .replaceAll('٫', '.');

  void _apply() {
    final fromText = _priceText(_from);
    final toText = _priceText(_to);
    final from = num.tryParse(fromText);
    final to = num.tryParse(toText);

    if ((fromText.isNotEmpty && from == null) ||
        (toText.isNotEmpty && to == null) ||
        !ProductParams.isValidPriceRange(from, to)) {
      setState(() => _invalidPrice = true);
      return;
    }

    widget.onApplyFilter(
      _draft.copyWith(priceFrom: from, priceTo: to, page: 1),
    );
    Navigator.pop(context);
  }

  void _reset() {
    setState(() {
      _draft = widget.navigationParams.copyWith(
        page: 1,
        search: widget.initialParams.search,
        priceFrom: null,
        priceTo: null,
      );
      _from.clear();
      _to.clear();
      _invalidPrice = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locked = widget.navigationParams;
    final l10n = context.localizations;
    final category = _draft.categoryId;
    final subCategory = _draft.subCategoryId;
    const spacing = SizedBox(height: 16);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .74,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              FilterHeader(
                onReset: _reset,
                onClose: () => Navigator.pop(context),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: screenPadding(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CategoryFilterSection(
                        selectedCategoryId: category,
                        onCategorySelected:
                            locked.categoryId != null ||
                                locked.subCategoryId != null ||
                                locked.divisionId != null
                            ? null
                            : (id) => setState(
                                () => _draft = _draft.withCategory(id),
                              ),
                      ),
                      spacing,
                      if (category != null)
                        ChildCategoryFilterSection(
                          key: ValueKey(('subCategory', category)),
                          title: l10n.subCategory,
                          selectedId: subCategory,
                          load: () => sl<ProductRepositoryImpl>()
                              .getSubcategory(id: category),
                          onSelected:
                              locked.subCategoryId != null ||
                                  locked.divisionId != null
                              ? null
                              : (id) => setState(
                                  () => _draft = _draft.withSubCategory(id),
                                ),
                        ),
                      if (category != null && subCategory != null)
                        ChildCategoryFilterSection(
                          key: ValueKey(('division', category, subCategory)),
                          title: l10n.division,
                          selectedId: _draft.divisionId,
                          load: () =>
                              sl<ProductRepositoryImpl>().getSubDivision(
                                id: subCategory,
                                categoryId: category,
                              ),
                          onSelected: locked.divisionId != null
                              ? null
                              : (id) => setState(
                                  () =>
                                      _draft = _draft.copyWith(divisionId: id),
                                ),
                        ),
                      BrandFilterSection(
                        selectedBrandId: _draft.brandId,
                        onBrandSelected: locked.brandId != null
                            ? null
                            : (id) => setState(
                                () => _draft = _draft.copyWith(brandId: id),
                              ),
                      ),
                      spacing,
                      ActiveSubstancesFilterSection(
                        selectedActiveSubstanceId: _draft.activeSubstanceId,
                        onActiveSubstanceSelected:
                            locked.activeSubstanceId != null
                            ? null
                            : (id) => setState(
                                () => _draft = _draft.copyWith(
                                  activeSubstanceId: id,
                                ),
                              ),
                      ),
                      spacing,
                      PriceRangeFilterSection(
                        priceFromController: _from,
                        priceToController: _to,
                        error: _invalidPrice
                            ? l10n.invalidProductPriceRange
                            : null,
                      ),
                      spacing,
                      SpecialFiltersSection(
                        isFeatured: _draft.isFeatured == true,
                        isNewArrival: _draft.isNewArrival == true,
                        isBestSeller: _draft.isBestSeller == true,
                        onFeaturedChanged: locked.isFeatured == true
                            ? null
                            : (value) => setState(
                                () =>
                                    _draft = _draft.copyWith(isFeatured: value),
                              ),
                        onNewArrivalChanged: locked.isNewArrival == true
                            ? null
                            : (value) => setState(
                                () => _draft = _draft.copyWith(
                                  isNewArrival: value,
                                ),
                              ),
                        onBestSellerChanged: locked.isBestSeller == true
                            ? null
                            : (value) => setState(
                                () => _draft = _draft.copyWith(
                                  isBestSeller: value,
                                ),
                              ),
                      ),
                      spacing,
                      FilterSectionTitle(title: l10n.sortBy),
                      DropdownButton<String>(
                        isExpanded: true,
                        value: _draft.sortBy == ProductParams.bestDealsSort
                            ? _draft.sortBy
                            : '',
                        items: [
                          DropdownMenuItem(
                            value: '',
                            child: Text(l10n.defaultProductSort),
                          ),
                          DropdownMenuItem(
                            value: ProductParams.bestDealsSort,
                            child: Text(l10n.bestDeals),
                          ),
                        ],
                        onChanged: (value) => setState(
                          () => _draft = _draft.copyWith(sortBy: value),
                        ),
                      ),
                      spacing,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: screenPadding(),
                child: CustomButton(press: _apply, text: l10n.applyFilter),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
