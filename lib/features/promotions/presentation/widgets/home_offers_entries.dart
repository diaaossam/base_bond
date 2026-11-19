import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import '../../../../config/environment/environment_helper.dart';
import '../../../../config/router/app_router.gr.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/extensions/color_extensions.dart';

class HomeOffersEntries extends StatelessWidget {
  const HomeOffersEntries({super.key});
  @override
  Widget build(BuildContext context) {
    if (!Environment.quotePreviewEnabled) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _entry(
              context,
              Icons.local_offer_outlined,
              context.localizations.offersTitle,
              () => context.router.push(const AllOffersRoute()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _entry(
              context,
              Icons.inventory_2_outlined,
              context.localizations.bundlesTitle,
              () => context.router.push(const AllBundlesRoute()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _entry(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback action,
  ) => Card(
    color: context.colorScheme.primaryContainer,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: action,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: context.colorScheme.onPrimaryContainer, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: context.colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
