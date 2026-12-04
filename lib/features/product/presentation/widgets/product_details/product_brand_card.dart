import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProductBrandCard extends StatelessWidget {
  const ProductBrandCard({
    super.key,
    required this.name,
    required this.logoUrl,
    required this.brandId,
  });

  final String name;
  final String logoUrl;
  final int? brandId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brandLabel = context.localizations.brand;
    final title = name.isEmpty ? brandLabel : name;
    final canOpenBrand = brandId != null && brandId! > 0;

    return Material(
      color: Color.alphaBlend(
        scheme.primary.withValues(alpha: 0.06),
        scheme.surfaceContainer,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.primary.withValues(alpha: 0.14)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canOpenBrand
            ? () => context.router.push(
                AllProductsRoute(
                  title: title,
                  initialParams: ProductParams(brandId: brandId),
                ),
              )
            : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 14, 10),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 46,
                  height: 46,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: logoUrl.isEmpty
                        ? scheme.primaryContainer
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _buildLogo(scheme),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty) ...[
                      Text(
                        brandLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              if (canOpenBrand) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.primary,
                  size: 22,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(ColorScheme scheme) {
    final fallback = Icon(
      Icons.storefront_outlined,
      size: 22,
      color: logoUrl.isEmpty ? scheme.onPrimaryContainer : scheme.primary,
    );
    if (logoUrl.isEmpty) return fallback;

    final uri = Uri.tryParse(logoUrl);
    if (uri?.path.toLowerCase().endsWith('.svg') == true) {
      return SvgPicture.network(
        logoUrl,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => fallback,
        errorBuilder: (_, error, stackTrace) => fallback,
      );
    }

    return CachedNetworkImage(
      imageUrl: logoUrl,
      fit: BoxFit.contain,
      placeholder: (_, url) => fallback,
      errorWidget: (_, url, error) => fallback,
    );
  }
}
