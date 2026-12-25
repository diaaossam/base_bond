import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/dependencies/injectable_dependencies.dart';
import '../../../../core/bloc/helper/base_state.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../widgets/app_bar/custom_app_bar.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../../product/presentation/widgets/product/product_shimmer.dart';
import '../../data/models/response/bundle_model.dart';
import '../cubit/discovery_details_cubit.dart';
import '../widgets/discovery_widgets.dart';
import '../widgets/bundle_purchase_controls.dart';

@RoutePage()
class BundleDetailsScreen extends StatelessWidget {
  final num bundleId;
  const BundleDetailsScreen({super.key, required this.bundleId});
  @override
  Widget build(BuildContext context) => DiscoveryGate(
    builder: (context) => BlocProvider(
      create: (_) => sl<BundleDetailsCubit>()..load(bundleId),
      child: Scaffold(
        appBar: CustomAppBar(title: context.localizations.bundleDetailsTitle),
        body: BlocBuilder<BundleDetailsCubit, BaseState<BundleModel>>(
          builder: (context, state) {
            if (state.isLoading || state.isInitial) {
              return const ProductShimmer();
            }
            if (state.isFailure) {
              return DiscoveryNotice(
                message: detailFailureMessage(context, state.error),
                retry: () => context.read<BundleDetailsCubit>().load(
                  bundleId,
                  refresh: true,
                ),
              );
            }
            final bundle = state.data;
            if (bundle == null) {
              return DiscoveryNotice(
                message: context.localizations.discoveryUnavailable,
              );
            }
            final note = bundle.note?.trim() ?? '';
            return RefreshIndicator(
              onRefresh: () => context.read<BundleDetailsCubit>().load(
                bundleId,
                refresh: true,
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  DiscoveryImage(image: bundle.image, height: 220),
                  const SizedBox(height: 18),
                  AppText(
                    text: bundle.title ?? '',
                    textSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                  if (bundle.description?.isNotEmpty == true)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: AppText(text: bundle.description!, textSize: 14),
                    ),
                  BundlePrices(bundle: bundle),
                  const SizedBox(height: 8),
                  AppText.body(
                    text: switch (bundle.availableUnits) {
                      null => context.localizations.bundleAvailabilityUnknown,
                      0 => context.localizations.bundleUnavailable,
                      final units =>
                        '${context.localizations.bundleAvailableUnits} ${discoveryNumber(context, units)}',
                    },
                    textSize: 12,
                  ),
                  if (note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: DiscoveryNote(note: note),
                    ),
                  const SizedBox(height: 20),
                  AppText(
                    text: context.localizations.bundleComponents,
                    textSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  for (final component in bundle.components)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 64,
                              child: DiscoveryImage(
                                image: component.image,
                                height: 64,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    text:
                                        component.title ?? component.sku ?? '',
                                    textSize: 13,
                                  ),
                                  AppText(
                                    text:
                                        '${context.localizations.bundleComponentQuantity}: ${component.quantity ?? ''}',
                                    textSize: 12,
                                  ),
                                  if (component.unitPrice != null)
                                    AppText(
                                      text:
                                          '${component.unitPrice} ${context.localizations.egp}',
                                      textSize: 12,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  BundlePurchaseControls(bundle: bundle),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
