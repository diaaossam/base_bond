import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/dependencies/injectable_dependencies.dart';
import '../../../../config/router/app_router.gr.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../widgets/app_bar/custom_app_bar.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../data/models/response/promotion_model.dart';
import '../cubit/discovery_list_cubit.dart';
import '../widgets/discovery_widgets.dart';
import '../widgets/promotion_summary.dart';

@RoutePage()
class AllOffersScreen extends StatelessWidget {
  const AllOffersScreen({super.key});

  @override
  Widget build(BuildContext context) => DiscoveryGate(
    builder: (context) => BlocProvider(
      create: (_) => sl<OffersCubit>()..refresh(),
      child: const _OffersList(),
    ),
  );
}

class _OffersList extends StatefulWidget {
  const _OffersList();

  @override
  State<_OffersList> createState() => _OffersListState();
}

class _OffersListState extends State<_OffersList> {
  OfferCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final l = context.localizations;
    final colors = context.colorScheme;
    final cubit = context.read<OffersCubit>();
    return Scaffold(
      backgroundColor: colors.surface,
      appBar: CustomAppBar(
        title: l.offersTitle,
        actions: [
          IconButton(
            tooltip: l.bestDeals,
            icon: const Icon(Icons.sell_outlined),
            onPressed: () => context.router.push(AllProductsRoute(
              title: l.bestDeals,
              initialParams: ProductParams(sortBy: ProductParams.bestDealsSort),
            )),
          ),
        ],
      ),
      body:
          BlocBuilder<
            OffersCubit,
            BaseState<DiscoveryListData<PromotionModel>>
          >(
            builder: (context, state) {
              final now = DateTime.now();
              final offers = state.data!.items;
              bool active(PromotionModel item) =>
                  PromotionSummary.active(item, now);
              final activeOffers = offers.where(active).toList();
              final visible = offers
                  .where(
                    (item) =>
                        _filter == null || OfferCategory.of(item) == _filter,
                  )
                  .toList();
              final count = visible.where(active).length;

              Widget chip(OfferCategory? type) {
                final selected = type == _filter;
                final label = type == null
                    ? l.discoveryAll
                    : promotionTypeLabel(context, type.type);
                final total = type == null
                    ? activeOffers.length
                    : activeOffers
                          .where((item) => OfferCategory.of(item) == type)
                          .length;
                final ink = selected && colors.brightness == Brightness.light
                    ? colors.onSecondary
                    : colors.onSurface;
                return Expanded(
                  child: Semantics(
                    button: true,
                    selected: selected,
                    child: Material(
                      shape: StadiumBorder(
                        side: BorderSide(color: colors.outline),
                      ),
                      clipBehavior: Clip.antiAlias,
                      color: selected
                          ? colors.secondaryContainer
                          : colors.surfaceContainer,
                      child: InkWell(
                        onTap: () => setState(() => _filter = type),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 3,
                              children: [
                                if (selected)
                                  Icon(Icons.check, size: 13, color: ink),
                                Flexible(
                                  child: AppText(
                                    text: label,
                                    align: TextAlign.center,
                                    textSize: 11.5,
                                    maxLines: 2,
                                    color: ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                DiscoveryPill(
                                  label: state.isSuccess
                                      ? discoveryNumber(context, total)
                                      : '–',
                                  fill: colors.surfaceContainerHighest,
                                  ink: colors.onSurface,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }

              return DiscoveryListBody<PromotionModel>(
                state: state,
                cubit: cubit,
                items: visible,
                errorMessage: l.offerListFailure,
                header: state.isSuccess && offers.isEmpty
                    ? null
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Column(
                          children: [
                            Row(
                              spacing: 6,
                              children: [
                                chip(null),
                                chip(OfferCategory.buy),
                                chip(OfferCategory.direct),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              spacing: 6,
                              children: [
                                chip(OfferCategory.spend),
                                chip(OfferCategory.rewards),
                              ],
                            ),
                            SizedBox(
                              height: 48,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: state.isSuccess
                                        ? Semantics(
                                            liveRegion: true,
                                            child: AppText.body(
                                              text: l.offerActiveCount(count),
                                              textSize: 13,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  if (_filter != null)
                                    TextButton(
                                      onPressed: () =>
                                          setState(() => _filter = null),
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                      ),
                                      child: AppText(
                                        text: l.offerClearFilter,
                                        textSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: colors.primary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                empty: offers.isEmpty || _filter == null
                    ? DiscoveryEmpty(
                        icon: Icons.local_offer_outlined,
                        title: l.offerNoneTitle,
                        message: l.offerNoneBody,
                        action: l.discoveryBrowse,
                        onAction: () => browseDiscoveryCatalog(context),
                        refresh: cubit.refresh,
                      )
                    : DiscoveryEmpty(
                        icon: Icons.local_offer_outlined,
                        title: l.offerFilteredTitle(
                          promotionTypeLabel(context, _filter!.type),
                        ),
                        message: l.offerFilteredBody,
                        action: l.offerClearFilter,
                        onAction: () => setState(() => _filter = null),
                        filtered: true,
                      ),
                itemBuilder: (offer) => PromotionCard(
                  promotion: offer,
                  now: now,
                  onDetails: () => context.router.push(
                    PromotionDetailsRoute(promotionId: offer.id!),
                  ),
                ),
              );
            },
          ),
    );
  }
}
