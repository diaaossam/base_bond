import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PopupCampaignArtwork extends StatelessWidget {
  const PopupCampaignArtwork({
    super.key,
    required this.image,
    required this.placeholderSize,
    required this.title,
    required this.description,
    this.productsLabel,
  });

  final String image;
  final double placeholderSize;
  final String title;
  final String description;
  final String? productsLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final loading = SizedBox.square(
      dimension: placeholderSize,
      child: ColoredBox(color: scheme.surfaceContainer),
    );
    final fallback = SizedBox.square(
      dimension: placeholderSize,
      child: ColoredBox(
        color: scheme.surfaceContainer,
        child: ExcludeSemantics(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 50, 16, 16),
            child: Column(
              children: [
                Image.asset('assets/images/logo.png', height: 38),
                if (title.isNotEmpty)
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                if (description.isNotEmpty)
                  Text(description, textAlign: TextAlign.center),
                if (productsLabel case final label?)
                  Text(
                    label,
                    style: TextStyle(color: scheme.primary),
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (image.isEmpty) return fallback;
    if (Uri.tryParse(image)?.path.toLowerCase().endsWith('.svg') == true) {
      return FittedBox(
        child: SvgPicture.network(
          image,
          placeholderBuilder: (_) => loading,
          errorBuilder: (_, error, stackTrace) => fallback,
          excludeFromSemantics: true,
        ),
      );
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return FittedBox(
      child: Image(
        image: CachedNetworkImageProvider(image),
        excludeFromSemantics: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || reduceMotion) {
            return frame == null ? loading : child;
          }
          if (frame == null) return loading;

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            builder: (context, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: child,
          );
        },
        errorBuilder: (_, error, stackTrace) => fallback,
      ),
    );
  }
}
