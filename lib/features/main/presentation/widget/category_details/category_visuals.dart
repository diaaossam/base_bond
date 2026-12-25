import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Duration categoryMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 220);

class CategoryImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;

  const CategoryImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final imageUrl = url?.trim() ?? '';
    final fallback = Center(
      child: Icon(Icons.image_outlined, color: scheme.onSurfaceVariant),
    );
    return ColoredBox(
      color: scheme.surfaceContainer,
      child: imageUrl.isEmpty
          ? fallback
          : AppImage.network(
              remoteImage: imageUrl,
              fit: fit,
              failedBuilder: (_) => fallback,
              loadingBuilder: (_) =>
                  const CategorySkeleton(height: double.infinity),
            ),
    );
  }
}

class CategorySkeleton extends StatelessWidget {
  final double height;

  const CategorySkeleton({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final block = Container(
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return block;
    return Shimmer.fromColors(
      baseColor: scheme.surfaceContainerHighest,
      highlightColor: scheme.surfaceContainerLow,
      child: block,
    );
  }
}

class CategoryLoadError extends StatelessWidget {
  final VoidCallback onRetry;

  const CategoryLoadError({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = context.localizations;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: context.colorScheme.error),
          const SizedBox(height: 4),
          AppText.body(text: l10n.somethingWentWrong, align: TextAlign.center),
          TextButton(
            onPressed: onRetry,
            child: AppText(
              text: l10n.tryAgain,
              align: TextAlign.center,
              color: context.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
