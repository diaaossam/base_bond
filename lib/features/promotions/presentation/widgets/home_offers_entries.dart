import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../config/environment/environment_helper.dart';
import '../../../../config/router/app_router.gr.dart';
import '../../../../core/extensions/app_localizations_extension.dart';
import '../../../../core/extensions/color_extensions.dart';

class HomeOffersEntries extends StatelessWidget {
  const HomeOffersEntries({super.key, this.offerIcon, this.bundleIcon});

  final String? offerIcon;
  final String? bundleIcon;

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
              offerIcon,
              context.localizations.offersTitle,
              () => context.router.push(const AllOffersRoute()),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _entry(
              context,
              Icons.inventory_2_outlined,
              bundleIcon,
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
    String? imageUrl,
    String title,
    VoidCallback action,
  ) {
    const radius = BorderRadius.all(Radius.circular(16));
    final colors = context.colorScheme;
    final fallback = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: colors.onPrimaryContainer, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );

    final uri = Uri.tryParse(imageUrl?.trim() ?? '');
    final hasImage =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    return Card(
      color: hasImage ? Colors.transparent : colors.primaryContainer,
      surfaceTintColor: hasImage ? Colors.transparent : null,
      shape: const RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: action,
        child: Semantics(
          label: title,
          excludeSemantics: true,
          child: hasImage
              ? Stack(
                  children: [
                    // Keep the default card's height, including wrapped text.
                    Visibility(
                      visible: false,
                      maintainState: true,
                      maintainAnimation: true,
                      maintainSize: true,
                      child: fallback,
                    ),
                    Positioned.fill(
                      child: _artwork(
                        uri,
                        ColoredBox(
                          color: colors.primaryContainer,
                          child: fallback,
                        ),
                      ),
                    ),
                  ],
                )
              : fallback,
        ),
      ),
    );
  }

  Widget _artwork(Uri uri, Widget fallback) {
    final url = uri.toString();
    if (uri.path.toLowerCase().endsWith('.svg')) {
      return SvgPicture.network(
        url,
        key: ValueKey(url),
        fit: BoxFit.cover,
        placeholderBuilder: (_) => fallback,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return CachedNetworkImage(
      key: ValueKey(url),
      imageUrl: url,
      fit: BoxFit.cover,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}
