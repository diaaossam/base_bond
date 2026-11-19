import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../config/router/app_router.gr.dart';
import '../../../../config/environment/environment_helper.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/extensions/color_extensions.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/services/network/error/failures.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../../../widgets/main_widget/custom_button.dart';
import '../../../product/data/models/request/product_params.dart';
import 'bundle_purchase_controls.dart';
import 'discovery_visuals.dart';
import 'promotion_summary.dart';
import '../cubit/discovery_list_cubit.dart';
import '../../data/models/response/bundle_model.dart';
import '../../data/models/response/promotion_model.dart';

export 'discovery_visuals.dart';

class DiscoveryGate extends StatelessWidget {
  final WidgetBuilder builder;

  const DiscoveryGate({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => Environment.quotePreviewEnabled
      ? builder(context)
      : Scaffold(
          body: SafeArea(
            child: DiscoveryNotice(
              message: context.localizations.discoveryPreviewOnly,
            ),
          ),
        );
}

class DiscoveryNotice extends StatelessWidget {
  final String message;
  final VoidCallback? retry;

  const DiscoveryNotice({super.key, required this.message, this.retry});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          retry == null ? Icons.local_offer_outlined : Icons.wifi_off_rounded,
          color: context.colorScheme.primary,
          size: 36,
        ),
        const SizedBox(height: 12),
        AppText(text: message, align: TextAlign.center, textSize: 13),
        if (retry != null)
          TextButton(
            onPressed: retry,
            child: Text(context.localizations.discoveryTryAgain),
          ),
      ],
    ),
  );
}

void browseDiscoveryCatalog(BuildContext context) {
  context.router.push(
    AllProductsRoute(
      title: context.localizations.products,
      initialParams: ProductParams(page: 1),
      fromHome: true,
    ),
  );
}

class DiscoveryEmpty extends StatelessWidget {
  const DiscoveryEmpty({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    required this.action,
    required this.onAction,
    this.refresh,
    this.filtered = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String action;
  final VoidCallback onAction;
  final VoidCallback? refresh;
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final size = filtered ? 104.0 : 160.0;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: size,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: size * .77,
                      width: size * .77,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.primaryContainer,
                      ),
                    ),
                    Icon(icon, size: size * .39, color: colors.primary),
                    PositionedDirectional(
                      top: size * .18,
                      end: size * .13,
                      child: Icon(
                        Icons.auto_awesome,
                        size: 18,
                        color: colors.primary,
                      ),
                    ),
                    PositionedDirectional(
                      bottom: size * .17,
                      start: size * .19,
                      child: Icon(
                        Icons.circle,
                        size: 8,
                        color: colors.secondary,
                      ),
                    ),
                    if (filtered)
                      PositionedDirectional(
                        bottom: 12,
                        end: 12,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: colors.secondaryContainer,
                          foregroundColor: colors.onSecondary,
                          child: const Icon(Icons.search, size: 22),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            AppText(
              text: title,
              textSize: message == null ? 14 : 20,
              align: TextAlign.center,
              fontWeight: FontWeight.w700,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: AppText.body(
                  text: message!,
                  textSize: 14,
                  align: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: 224,
              child: CustomButton(
                text: action,
                press: onAction,
                textSize: 14,
                height: 52,
                radius: 12,
              ),
            ),
            if (refresh != null)
              TextButton(
                onPressed: refresh,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(context.localizations.discoveryRefresh),
              ),
          ],
        ),
      ),
    );
  }
}

class DiscoveryListBody<T> extends StatelessWidget {
  const DiscoveryListBody({
    super.key,
    required this.state,
    required this.cubit,
    required this.items,
    required this.itemBuilder,
    required this.empty,
    required this.errorMessage,
    this.header,
    this.bundles = false,
  });

  final BaseState<DiscoveryListData<T>> state;
  final DiscoveryListCubit<T> cubit;
  final List<T> items;
  final Widget Function(T item) itemBuilder;
  final Widget empty;
  final String errorMessage;
  final Widget? header;
  final bool bundles;

  @override
  Widget build(BuildContext context) {
    final data = state.data!;
    final loading = state.isLoading || state.isInitial;
    return SafeArea(
      top: false,
      child: RefreshIndicator(
        onRefresh: cubit.refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (header != null) SliverToBoxAdapter(child: header),
            if (loading)
              SliverToBoxAdapter(child: DiscoverySkeleton(bundles: bundles))
            else if (state.isFailure)
              SliverFillRemaining(
                hasScrollBody: false,
                child: DiscoveryEmpty(
                  icon: Icons.wifi_off_rounded,
                  title: errorMessage,
                  action: context.localizations.discoveryTryAgain,
                  onAction: cubit.refresh,
                ),
              )
            else if (items.isEmpty && !data.hasMore)
              SliverFillRemaining(hasScrollBody: false, child: empty)
            else ...[
              if (items.isEmpty) SliverToBoxAdapter(child: empty),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: itemBuilder(items[index]),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: DiscoveryPageFooter<T>(data: data, cubit: cubit),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DiscoverySkeleton extends StatelessWidget {
  const DiscoverySkeleton({super.key, this.bundles = false});

  final bool bundles;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
    );
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Shimmer.fromColors(
          enabled: !MediaQuery.disableAnimationsOf(context),
          baseColor: colors.surfaceContainerHighest,
          highlightColor: colors.surfaceContainer,
          child: Column(
            children: List.generate(
              4,
              (_) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DiscoveryTile(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: bundles
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 8,
                            children: [
                              bar(124, 44),
                              bar(144, 16),
                              bar(72, 12),
                              bar(164, 18),
                              bar(double.infinity, 48),
                            ],
                          )
                        : Row(
                            children: [
                              bar(80, 80),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 4,
                                  children: [
                                    bar(64, 14),
                                    bar(144, 16),
                                    bar(80, 20),
                                    bar(96, 12),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DiscoveryTile extends StatelessWidget {
  const DiscoveryTile({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colorScheme.surfaceContainer,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: context.colorScheme.outline),
    ),
    child: child,
  );
}

class PromotionCard extends StatelessWidget {
  const PromotionCard({
    super.key,
    required this.promotion,
    required this.onDetails,
    required this.now,
  });

  final PromotionModel promotion;
  final VoidCallback onDetails;
  final DateTime now;

  @override
  Widget build(BuildContext context) => DiscoveryTile(
    child: InkWell(
      onTap: onDetails,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: PromotionSummary(promotion: promotion, now: now),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14),
          ],
        ),
      ),
    ),
  );
}

num? bundleSavingsPercent(BundleModel bundle) {
  final reported = bundle.savingsPercentage;
  final old = bundle.originalTotal;
  final price = bundle.price;
  if (reported != null) return reported;
  return old != null && price != null && old > 0
      ? (old - price) / old * 100
      : null;
}

class BundlePrices extends StatelessWidget {
  const BundlePrices({super.key, required this.bundle});

  final BundleModel bundle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final old = bundle.originalTotal;
    final price = bundle.price;
    final percent = bundleSavingsPercent(bundle);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (old != null && price != null && old > price)
          AppText(
            text: discoveryMoney(context, old),
            textSize: 12,
            textDecoration: TextDecoration.lineThrough,
          ),
        if (price != null)
          AppText(
            text: discoveryMoney(context, price),
            textSize: 17,
            fontWeight: FontWeight.w800,
            color: colors.primary,
          ),
        if (percent != null && percent > 0)
          DiscoveryPill(
            label: context.localizations.bundleSavePercent(
              discoveryPercent(context, percent),
            ),
            fill: colors.secondaryContainer,
            ink: colors.brightness == Brightness.dark
                ? colors.secondary
                : colors.onSecondary,
          ),
      ],
    );
  }
}

class BundleCard extends StatelessWidget {
  const BundleCard({super.key, required this.bundle, required this.onDetails});

  final BundleModel bundle;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final components = bundle.components;
    return DiscoveryTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onDetails,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        if (components.isNotEmpty)
                          SizedBox(
                            height: 44,
                            width:
                                44 + (components.length.clamp(1, 4) - 1) * 36,
                            child: Stack(
                              children: [
                                for (final (index, component)
                                    in components.take(3).indexed)
                                  PositionedDirectional(
                                    start: index * 36,
                                    child: Container(
                                      width: 44,
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: colors.surfaceContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: DiscoveryImage(
                                        image: component.image,
                                        height: 40,
                                        radius: 10,
                                        fit: BoxFit.contain,
                                        icon: Icons.inventory_2_outlined,
                                      ),
                                    ),
                                  ),
                                if (components.length > 3)
                                  PositionedDirectional(
                                    start: 108,
                                    child: Container(
                                      width: 40,
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: colors.primaryContainer,
                                        border: Border.all(
                                          color: colors.surfaceContainer,
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: AppText(
                                        text:
                                            '+${discoveryNumber(context, components.length - 3)}',
                                        fontWeight: FontWeight.w800,
                                        color: colors.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        AppText(
                          text: bundle.title?.trim().isNotEmpty == true
                              ? bundle.title!
                              : context.localizations.bundle,
                          textSize: 16,
                          maxLines: 1,
                          fontWeight: FontWeight.w700,
                        ),
                        AppText.body(
                          text: context.localizations.bundleItemCount(
                            components.length,
                          ),
                          textSize: 12,
                        ),
                        BundlePrices(bundle: bundle),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: BundlePurchaseControls(bundle: bundle, compact: true),
          ),
        ],
      ),
    );
  }
}

String detailFailureMessage(BuildContext context, Object? failure) =>
    failure is Failure && failure.statusCode == 404
    ? context.localizations.discoveryUnavailable
    : context.localizations.discoveryLoadFailed;

class DiscoveryPageFooter<T> extends StatelessWidget {
  final DiscoveryListData<T> data;
  final DiscoveryListCubit<T> cubit;

  const DiscoveryPageFooter({
    super.key,
    required this.data,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: data.loadingMore
        ? const LinearProgressIndicator()
        : data.pageFailure != null
        ? DiscoveryNotice(
            message: context.localizations.discoveryLoadFailed,
            retry: () => cubit.loadMore(),
          )
        : data.hasMore && data.paginationBlocked
        ? DiscoveryNotice(
            message: context.localizations.discoveryPaginationPending,
          )
        : data.hasMore
        ? TextButton(
            onPressed: () => cubit.loadMore(),
            child: Text(context.localizations.discoveryMore),
          )
        : const SizedBox.shrink(),
  );
}
