import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/global_models/generic_model.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/category_details/category_details_cubit.dart';
import '../../cubit/category_details/category_details_data.dart';
import 'category_visuals.dart';

class CategoryContent extends StatelessWidget {
  const CategoryContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      CategoryDetailsCubit,
      CategoryDetailsData,
      CategoryModel?
    >(
      selector: (state) => state.category,
      builder: (context, category) {
        if (category == null) return const _CategorySkeletons();
        return TweenAnimationBuilder<double>(
          key: ValueKey(category.id),
          tween: Tween(begin: 0.0, end: 1.0),
          duration: categoryMotion(context),
          curve: Curves.easeOut,
          builder: (_, opacity, child) =>
              Opacity(opacity: opacity, child: child),
          child: _CategoryPane(category: category),
        );
      },
    );
  }
}

class _CategoryPane extends StatelessWidget {
  final CategoryModel category;

  const _CategoryPane({required this.category});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoryDetailsCubit>();
    final title = category.title ?? context.localizations.products;
    return BlocSelector<
      CategoryDetailsCubit,
      CategoryDetailsData,
      (BaseState<List<GenericModel>>, int?)
    >(
      selector: (state) => (state.subcategories, state.expandedSubcategoryId),
      builder: (context, selection) {
        final (subcategories, expandedId) = selection;
        final nodes = subcategories.data ?? const <GenericModel>[];
        final isEmptySuccess = subcategories.isSuccess && nodes.isEmpty;
        final expandedIndex = nodes.indexWhere((node) => node.id == expandedId);
        final firstSectionCount = expandedIndex < 0
            ? nodes.length
            : expandedIndex + 1;

        return CustomScrollView(
          primary: false,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              sliver: SliverToBoxAdapter(
                child: AppText.title(text: title, textSize: 18, maxLines: 3),
              ),
            ),
            if (subcategories.isLoading || subcategories.isInitial)
              const SliverToBoxAdapter(child: _CategorySkeletons()),
            if (subcategories.isFailure)
              SliverToBoxAdapter(
                child: CategoryLoadError(onRetry: cubit.loadSubcategories),
              ),
            if (isEmptySuccess)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverToBoxAdapter(
                  child: _BannerCard(
                    title: title,
                    image: category.image,
                    params: cubit.state.productScope()!,
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverList.builder(
                itemCount: firstSectionCount,
                itemBuilder: (_, index) => _SubcategoryBanner(
                  subcategory: nodes[index],
                  expanded: index == expandedIndex,
                ),
              ),
            ),
            if (expandedIndex >= 0) ...[
              _Divisions(subcategoryId: expandedId!),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverList.builder(
                  itemCount: nodes.length - firstSectionCount,
                  itemBuilder: (_, index) => _SubcategoryBanner(
                    subcategory: nodes[firstSectionCount + index],
                    expanded: false,
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ],
        );
      },
    );
  }
}

class _SubcategoryBanner extends StatelessWidget {
  final GenericModel subcategory;
  final bool expanded;

  const _SubcategoryBanner({required this.subcategory, required this.expanded});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoryDetailsCubit>();
    final title = subcategory.title ?? context.localizations.subCategory;
    return _BannerCard(
      title: title,
      image: subcategory.image,
      params: cubit.state.productScope(subcategoryId: subcategory.id)!,
      footer: _DivisionToggle(
        subcategoryId: subcategory.id!,
        expanded: expanded,
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final String title;
  final String? image;
  final ProductParams params;
  final Widget? footer;

  const _BannerCard({
    required this.title,
    required this.image,
    required this.params,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (image?.trim().isNotEmpty == true)
              LayoutBuilder(
                builder: (context, constraints) => SizedBox(
                  height: (constraints.maxWidth / 2.2).clamp(72.0, 180.0),
                  child: CategoryImage(url: image, fit: BoxFit.cover),
                ),
              ),
            Padding(
              padding: EdgeInsets.fromLTRB(12, 12, 12, footer == null ? 12 : 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppText.title(text: title, maxLines: 3),
                  const SizedBox(height: 6),
                  _ShopButton(title: title, params: params),
                  if (footer != null) footer!,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DivisionToggle extends StatelessWidget {
  final int subcategoryId;
  final bool expanded;

  const _DivisionToggle({required this.subcategoryId, required this.expanded});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CategoryDetailsCubit, CategoryDetailsData, bool>(
      selector: (state) =>
          state.expandedSubcategoryId == subcategoryId &&
          state.divisions.isSuccess &&
          state.divisions.data!.isEmpty,
      builder: (context, empty) {
        if (empty) return const SizedBox(height: 6);
        final l10n = context.localizations;
        return TextButton(
          onPressed: () => context
              .read<CategoryDetailsCubit>()
              .toggleSubcategory(subcategoryId),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: AppText(
                  text: expanded ? l10n.hideDivisions : l10n.browseDivisions,
                  color: context.colorScheme.primary,
                  align: TextAlign.center,
                ),
              ),
              Icon(expanded ? Icons.expand_less : Icons.expand_more),
            ],
          ),
        );
      },
    );
  }
}

class _ShopButton extends StatelessWidget {
  final String title;
  final ProductParams params;

  const _ShopButton({required this.title, required this.params});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return FilledButton(
      onPressed: () => context.router.push(
        AllProductsRoute(title: title, initialParams: params),
      ),
      child: AppText.body(
        text: context.localizations.shopAllProducts,
        color: scheme.onPrimary,
        align: TextAlign.center,
      ),
    );
  }
}

class _Divisions extends StatelessWidget {
  final int subcategoryId;

  const _Divisions({required this.subcategoryId});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      CategoryDetailsCubit,
      CategoryDetailsData,
      BaseState<List<GenericModel>>
    >(
      selector: (state) => state.divisions,
      builder: (context, divisions) {
        if (divisions.isFailure) {
          return SliverToBoxAdapter(
            child: CategoryLoadError(
              onRetry: context.read<CategoryDetailsCubit>().loadDivisions,
            ),
          );
        }
        if (!divisions.isSuccess) {
          return const SliverPadding(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 8),
            sliver: SliverToBoxAdapter(child: CategorySkeleton(height: 96)),
          );
        }
        final nodes = divisions.data!;
        if (nodes.isEmpty) return const SliverToBoxAdapter();

        final cubit = context.read<CategoryDetailsCubit>();
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          sliver: SliverLayoutBuilder(
            builder: (_, constraints) {
              const spacing = 6.0;
              final tileWidth = (constraints.crossAxisExtent - 2 * spacing) / 3;
              final diameter = (tileWidth - 8).clamp(0.0, 72.0);
              return SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: diameter + 72,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                ),
                itemCount: nodes.length,
                itemBuilder: (_, index) {
                  final division = nodes[index];
                  return _DivisionTile(
                    division: division,
                    diameter: diameter,
                    params: cubit.state.productScope(
                      subcategoryId: subcategoryId,
                      divisionId: division.id,
                    )!,
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _DivisionTile extends StatelessWidget {
  final GenericModel division;
  final double diameter;
  final ProductParams params;

  const _DivisionTile({
    required this.division,
    required this.diameter,
    required this.params,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.localizations;
    final title = division.title ?? l10n.division;
    final count = division.productsCount;
    return Semantics(
      button: true,
      child: Material(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.router.push(
            AllProductsRoute(title: title, initialParams: params),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Column(
              children: [
                SizedBox.square(
                  dimension: diameter,
                  child: ClipOval(child: CategoryImage(url: division.image)),
                ),
                const SizedBox(height: 4),
                AppText.body(text: title, align: TextAlign.center, maxLines: 2),
                if (count != null)
                  AppText.hint(
                    text: l10n.categoryProductCount(count),
                    align: TextAlign.center,
                    maxLines: 2,
                    textSize: 10,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategorySkeletons extends StatelessWidget {
  const _CategorySkeletons();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CategorySkeleton(height: 122),
        SizedBox(height: 8),
        CategorySkeleton(height: 100),
      ],
    ),
  );
}
