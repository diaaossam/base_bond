import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/dependencies/injectable_dependencies.dart';
import '../../../../config/router/app_router.gr.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../widgets/app_bar/custom_app_bar.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../data/models/response/bundle_model.dart';
import '../cubit/discovery_list_cubit.dart';
import '../widgets/discovery_widgets.dart';

enum _BundleSort { savings, newest, price }

@RoutePage()
class AllBundlesScreen extends StatelessWidget {
  const AllBundlesScreen({super.key});

  @override
  Widget build(BuildContext context) => DiscoveryGate(
    builder: (context) => BlocProvider(
      create: (_) => sl<BundlesCubit>()..refresh(),
      child: const _BundlesList(),
    ),
  );
}

class _BundlesList extends StatefulWidget {
  const _BundlesList();

  @override
  State<_BundlesList> createState() => _BundlesListState();
}

class _BundlesListState extends State<_BundlesList> {
  _BundleSort _sort = _BundleSort.savings;

  int _compare(BundleModel first, BundleModel second) {
    final result = switch (_sort) {
      _BundleSort.savings => (bundleSavingsPercent(second) ?? -1).compareTo(
        bundleSavingsPercent(first) ?? -1,
      ),
      _BundleSort.newest =>
        (second.startsAt?.millisecondsSinceEpoch ?? 0).compareTo(
          first.startsAt?.millisecondsSinceEpoch ?? 0,
        ),
      _BundleSort.price => (first.price ?? double.infinity).compareTo(
        second.price ?? double.infinity,
      ),
    };
    return result == 0 ? second.id!.compareTo(first.id!) : result;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.localizations;
    final colors = context.colorScheme;
    final cubit = context.read<BundlesCubit>();
    String label(_BundleSort sort) => switch (sort) {
      _BundleSort.savings => l.bundleSortSavings,
      _BundleSort.newest => l.bundleSortNewest,
      _BundleSort.price => l.bundleSortPrice,
    };
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CustomAppBar(
        titleWidget: AppText(
          text: l.bundlesTitle,
          textSize: 21,
          fontWeight: FontWeight.w800,
          color: colors.primary,
        ),
        leadingWidth: 56,
        leadingWidget: const BackButton(),
      ),
      body:
          BlocBuilder<BundlesCubit, BaseState<DiscoveryListData<BundleModel>>>(
            builder: (context, state) {
              final data = state.data!;
              final bundles = [...data.items]..sort(_compare);
              return DiscoveryListBody<BundleModel>(
                state: state,
                cubit: cubit,
                items: bundles,
                errorMessage: l.bundleListFailure,
                bundles: true,
                header: bundles.isEmpty
                    ? null
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: AppText.body(
                                text: l.bundleResultCount(
                                  data.totalDataCount ?? bundles.length,
                                ),
                                textSize: 13,
                                maxLines: 1,
                              ),
                            ),
                            PopupMenuButton<_BundleSort>(
                              tooltip: l.bundleSortLabel,
                              initialValue: _sort,
                              onSelected: (value) =>
                                  setState(() => _sort = value),
                              itemBuilder: (context) => [
                                for (final sort in _BundleSort.values)
                                  PopupMenuItem(
                                    value: sort,
                                    child: Text(label(sort)),
                                  ),
                              ],
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainer,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: colors.outline),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppText(
                                      text: label(_sort),
                                      textSize: 13,
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    Icon(
                                      Icons.arrow_drop_down,
                                      color: colors.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                empty: DiscoveryEmpty(
                  icon: Icons.inventory_2_outlined,
                  title: l.bundleNoneTitle,
                  message: l.bundleNoneBody,
                  action: l.discoveryBrowse,
                  onAction: () => browseDiscoveryCatalog(context),
                ),
                itemBuilder: (bundle) => BundleCard(
                  key: ValueKey(bundle.id),
                  bundle: bundle,
                  onDetails: () => context.router.push(
                    BundleDetailsRoute(bundleId: bundle.id!),
                  ),
                ),
              );
            },
          ),
    );
  }
}
