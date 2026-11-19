import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Contains the entire API artwork, including portrait images and baked-in copy.
class PopupCampaignArtwork extends StatelessWidget {
  const PopupCampaignArtwork({
    super.key,
    required this.image,
    required this.height,
  });

  final String image;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = _BrandArtwork(color: scheme.secondary);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: image.isEmpty
          ? fallback
          : Uri.tryParse(image)?.path.toLowerCase().endsWith('.svg') == true
          ? SvgPicture.network(
              image,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => fallback,
              errorBuilder: (_, error, stackTrace) => fallback,
              excludeFromSemantics: true,
            )
          : CachedNetworkImage(
              imageUrl: image,
              fit: BoxFit.contain,
              width: double.infinity,
              fadeInDuration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              placeholder: (_, url) => fallback,
              errorWidget: (_, url, error) => fallback,
            ),
    );
  }
}

class _BrandArtwork extends StatelessWidget {
  const _BrandArtwork({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primaryContainer, scheme.surfaceContainer],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            PositionedDirectional(
              end: -28,
              top: -48,
              child: _Orbit(size: 200, color: color.withValues(alpha: 0.25)),
            ),
            PositionedDirectional(
              start: -42,
              bottom: -70,
              child: _Orbit(
                size: 180,
                color: scheme.primary.withValues(alpha: 0.08),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Image.asset(
                'assets/images/logo.png',
                width: 140,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Orbit extends StatelessWidget {
  const _Orbit({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: color, width: 24),
    ),
  );
}
