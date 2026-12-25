import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/category_details/category_details_cubit.dart';
import '../../cubit/category_details/category_details_data.dart';
import 'category_visuals.dart';

class CategorySidebar extends StatelessWidget {
  const CategorySidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      CategoryDetailsCubit,
      CategoryDetailsData,
      BaseState<List<CategoryModel>>
    >(
      selector: (state) => state.catalog,
      builder: (context, catalog) {
        if (catalog.isFailure) {
          return ListView(
            padding: const EdgeInsets.all(6),
            children: [
              CategoryLoadError(
                onRetry: context.read<CategoryDetailsCubit>().load,
              ),
            ],
          );
        }
        if (!catalog.isSuccess) {
          return ListView.builder(
            padding: const EdgeInsets.all(6),
            itemCount: 7,
            itemBuilder: (_, _) => const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: CategorySkeleton(height: 84),
            ),
          );
        }

        final categories = catalog.data!;
        return ListView.separated(
          padding: const EdgeInsets.all(6),
          itemCount: categories.length,
          separatorBuilder: (_, _) => const SizedBox(height: 4),
          itemBuilder: (_, index) => _CategoryTile(category: categories[index]),
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel category;

  const _CategoryTile({required this.category});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return BlocSelector<CategoryDetailsCubit, CategoryDetailsData, bool>(
      selector: (state) => state.category?.id == category.id,
      builder: (context, selected) {
        return Semantics(
          button: true,
          selected: selected,
          child: AnimatedContainer(
            duration: categoryMotion(context),
            decoration: BoxDecoration(
              color: selected ? scheme.primaryContainer : scheme.surface,
              border: Border.all(
                color: selected ? scheme.primary : scheme.surface,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => context
                    .read<CategoryDetailsCubit>()
                    .selectCategory(category),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      SizedBox.square(
                        dimension: 48,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CategoryImage(url: category.image),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AppText.body(
                        text: category.title ?? '',
                        align: TextAlign.center,
                        maxLines: 3,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurface,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
