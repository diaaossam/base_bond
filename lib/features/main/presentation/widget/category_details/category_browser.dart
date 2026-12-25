import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/main/data/models/category_model.dart';
import 'package:bond/widgets/app_bar/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/category_details/category_details_cubit.dart';
import '../../cubit/category_details/category_details_data.dart';
import '../category/empty_category_design.dart';
import 'category_sidebar.dart';
import 'category_visuals.dart';
import 'subdivision_list.dart';

class CategoryBrowser extends StatelessWidget {
  final CategoryModel? initialCategory;

  const CategoryBrowser({super.key, this.initialCategory});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<CategoryDetailsCubit>()..load(initialCategory: initialCategory),
      child: Scaffold(
        appBar: CustomAppBar(title: context.localizations.allCategories),
        body: SafeArea(
          top: false,
          child:
              BlocSelector<
                CategoryDetailsCubit,
                CategoryDetailsData,
                ({bool failed, bool empty})
              >(
                selector: (state) => (
                  failed: state.category == null && state.catalog.isFailure,
                  empty: state.catalog.isSuccess && state.category == null,
                ),
                builder: (context, status) {
                  if (status.failed) {
                    return Center(
                      child: CategoryLoadError(
                        onRetry: context.read<CategoryDetailsCubit>().load,
                      ),
                    );
                  }
                  if (status.empty) return const EmptyCategories();

                  return LayoutBuilder(
                    builder: (_, constraints) => Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: (constraints.maxWidth / 4).clamp(72.0, 144.0),
                          child: const CategorySidebar(),
                        ),
                        const VerticalDivider(width: 1),
                        const Expanded(child: CategoryContent()),
                      ],
                    ),
                  );
                },
              ),
        ),
      ),
    );
  }
}
