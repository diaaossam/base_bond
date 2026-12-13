import 'package:auto_route/auto_route.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/product/data/models/response/product_comparison_model.dart';
import 'package:bond/features/product/data/repositories/product_repository_impl.dart';
import 'package:bond/features/product/presentation/cubit/compare/compare_selection_cubit.dart';
import 'package:bond/features/product/presentation/cubit/compare/product_comparison_cubit.dart';
import 'package:bond/features/product/presentation/cubit/wishlist/wishlist_cubit.dart';
import 'package:bond/features/promotions/presentation/widgets/discovery_widgets.dart';
import 'package:bond/widgets/app_bar/custom_app_bar.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../config/dependencies/injectable_dependencies.dart';
import '../widgets/compare/comparison_table.dart';

@RoutePage()
class ProductComparisonScreen extends StatelessWidget {
  const ProductComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              ProductComparisonCubit(sl<ProductRepositoryImpl>())
                ..load(context.read<CompareSelectionCubit>().state.ids),
        ),
        BlocProvider(create: (_) => sl<WishlistCubit>()),
      ],
      child: const _ProductComparisonView(),
    );
  }
}

class _ProductComparisonView extends StatefulWidget {
  const _ProductComparisonView();

  @override
  State<_ProductComparisonView> createState() => _ProductComparisonViewState();
}

class _ProductComparisonViewState extends State<_ProductComparisonView> {
  bool _differencesOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.localizations;
    final scheme = context.colorScheme;
    return BlocListener<CompareSelectionCubit, CompareSelectionState>(
      listenWhen: (previous, current) =>
          previous.ids.join() != current.ids.join(),
      listener: (context, state) {
        context.read<ProductComparisonCubit>().load(state.ids);
      },
      child: Scaffold(
        backgroundColor: scheme.surface,
        appBar: CustomAppBar(title: l10n.compareProducts, showBackButton: true),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(12.w),
                  child: AppText(
                    text: l10n.compareNotInterchangeable,
                    textSize: 11,
                    maxLines: 4,
                  ),
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              title: AppText(text: l10n.compareDifferencesOnly, textSize: 12),
              value: _differencesOnly,
              onChanged: (value) => setState(() => _differencesOnly = value),
            ),
            Expanded(
              child:
                  BlocBuilder<
                    ProductComparisonCubit,
                    BaseState<ProductComparison>
                  >(
                    builder: (context, state) {
                      final cubit = context.read<ProductComparisonCubit>();
                      final ids = context
                          .read<CompareSelectionCubit>()
                          .state
                          .ids;
                      if (ids.length < 2 ||
                          (state.isSuccess && state.data?.canDisplay != true)) {
                        return _scrollStatus(
                          DiscoveryEmpty(
                            icon: Icons.compare_arrows,
                            title: l10n.compareSelectMore,
                            action: l10n.back,
                            onAction: () => context.router.maybePop(),
                          ),
                        );
                      }
                      if (state.isLoading || state.isInitial) {
                        return const _ComparisonShimmer();
                      }
                      if (state.isFailure) {
                        final message = state.error?.toString().trim();
                        return _scrollStatus(
                          DiscoveryEmpty(
                            icon: Icons.wifi_off_rounded,
                            title: message == null || message.isEmpty
                                ? l10n.somethingWentWrong
                                : message,
                            action: l10n.discoveryTryAgain,
                            onAction: () => cubit.load(ids, force: true),
                          ),
                        );
                      }
                      final comparison =
                          state.data ?? const ProductComparison();
                      return RefreshIndicator(
                        onRefresh: () => cubit.load(ids, force: true),
                        child: ComparisonTable(
                          products: comparison.products,
                          rows: comparison.rows,
                          differencesOnly: _differencesOnly,
                          onRemove: (product) => context
                              .read<CompareSelectionCubit>()
                              .remove(product.id),
                        ),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scrollStatus(Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          onRefresh: () => context.read<ProductComparisonCubit>().load(
            context.read<CompareSelectionCubit>().state.ids,
            force: true,
          ),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [SizedBox(height: constraints.maxHeight, child: child)],
          ),
        );
      },
    );
  }
}

class _ComparisonShimmer extends StatelessWidget {
  const _ComparisonShimmer();

  @override
  Widget build(BuildContext context) {
    final base = context.colorScheme.surfaceContainerHighest;
    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        for (var index = 0; index < 6; index++)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Shimmer.fromColors(
              baseColor: base,
              highlightColor: context.colorScheme.surface,
              child: Container(
                height: index == 0 ? 160.h : 48.h,
                decoration: BoxDecoration(
                  color: base,
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
