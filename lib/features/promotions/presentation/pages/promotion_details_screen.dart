import 'package:auto_route/auto_route.dart' show RoutePage;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/dependencies/injectable_dependencies.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../widgets/app_bar/custom_app_bar.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../../../widgets/main_widget/custom_button.dart';
import '../../../product/presentation/widgets/product/product_shimmer.dart';
import '../../data/models/response/promotion_model.dart';
import '../cubit/discovery_details_cubit.dart';
import '../widgets/discovery_widgets.dart';
import '../widgets/promotion_products_section.dart';
import '../widgets/promotion_summary.dart';
import '../widgets/promotion_conditions.dart';

@RoutePage()
class PromotionDetailsScreen extends StatelessWidget {
  final num promotionId;
  final String? initialRole;
  const PromotionDetailsScreen({
    super.key,
    required this.promotionId,
    this.initialRole,
  });
  @override
  Widget build(BuildContext context) => DiscoveryGate(
    builder: (context) => BlocProvider(
      create: (_) => sl<PromotionDetailsCubit>()..load(promotionId),
      child: Scaffold(
        appBar: CustomAppBar(
          title: context.localizations.promotionDetailsTitle,
        ),
        body: BlocBuilder<PromotionDetailsCubit, BaseState<PromotionModel>>(
          builder: (context, state) {
            if (state.isInitial || state.isLoading) {
              return const SingleChildScrollView(child: ProductShimmer());
            }
            if (state.isFailure) {
              return DiscoveryNotice(
                message: detailFailureMessage(context, state.error),
                retry: () => context.read<PromotionDetailsCubit>().load(
                  promotionId,
                  refresh: true,
                ),
              );
            }
            final promotion = state.data;
            if (promotion == null || promotion.id == null) {
              return DiscoveryNotice(
                message: context.localizations.discoveryUnavailable,
              );
            }
            return _PromotionDetailsBody(
              promotion: promotion,
              initialRole: initialRole,
              onRefresh: () => context.read<PromotionDetailsCubit>().load(
                promotionId,
                refresh: true,
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _PromotionDetailsBody extends StatefulWidget {
  const _PromotionDetailsBody({
    required this.promotion,
    required this.initialRole,
    required this.onRefresh,
  });

  final PromotionModel promotion;
  final String? initialRole;
  final Future<void> Function() onRefresh;

  @override
  State<_PromotionDetailsBody> createState() => _PromotionDetailsBodyState();
}

class _PromotionDetailsBodyState extends State<_PromotionDetailsBody> {
  final _products = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final p = widget.promotion;
    final now = DateTime.now();
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      spacing: 16,
                      children: [
                        DiscoveryTile(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: PromotionSummary(
                              promotion: p,
                              now: now,
                              details: true,
                            ),
                          ),
                        ),
                        PromotionConditions(promotion: p),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    key: _products,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: AppText(
                      text: context.localizations.offerIncludedProducts,
                      textSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PromotionProductsSection(
                  key: ValueKey(p.id),
                  promotion: p,
                  initialRole: widget.initialRole,
                ),
              ],
            ),
          ),
        ),
        if (PromotionSummary.active(p, now))
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: CustomButton(
                text: context.localizations.offerShopNow,
                textSize: 14,
                height: 52,
                radius: 12,
                press: () {
                  final anchor = _products.currentContext;
                  if (anchor != null) {
                    Scrollable.ensureVisible(
                      anchor,
                      duration: const Duration(milliseconds: 250),
                    );
                  }
                },
              ),
            ),
          ),
      ],
    );
  }
}
