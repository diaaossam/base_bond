import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:flutter/material.dart';

import 'popup_campaign_artwork.dart';

class HomeBannerPopupDialog extends StatelessWidget {
  const HomeBannerPopupDialog({
    super.key,
    required this.banner,
    required this.parentContext,
  });

  final BannersModel banner;
  final BuildContext parentContext;

  static Future<bool?> show({
    required BuildContext context,
    required BannersModel banner,
  }) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      transitionDuration: Duration(milliseconds: reduceMotion ? 0 : 280),
      pageBuilder: (_, animation, secondaryAnimation) =>
          HomeBannerPopupDialog(banner: banner, parentContext: context),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        if (reduceMotion) return child;
        final progress = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: progress,
          child: ScaleTransition(
            alignment: Alignment.topCenter,
            scale: Tween<double>(begin: 0.97, end: 1).animate(progress),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = banner.title?.trim() ?? '';
    final description = banner.description?.trim() ?? '';
    final image = banner.imageUrl?.trim().isNotEmpty == true
        ? banner.imageUrl!.trim()
        : banner.image?.trim() ?? '';
    final hasProducts = banner.ids?.isNotEmpty == true;
    final productsLabel = context.localizations.products;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = math.min(constraints.maxWidth * 0.75, 420.0);
            final placeholderSize = math.min(maxWidth, constraints.maxHeight);

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Material(
                  type: MaterialType.transparency,
                  borderRadius: BorderRadius.circular(4),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Semantics(
                        label: [
                          if (title.isNotEmpty) title,
                          if (description.isNotEmpty) description,
                          if (hasProducts) productsLabel,
                        ].join('\n'),
                        child: InkWell(
                          onTap: hasProducts
                              ? () => _openProducts(context)
                              : null,
                          child: PopupCampaignArtwork(
                            image: image,
                            placeholderSize: placeholderSize,
                            title: title,
                            description: description,
                            productsLabel: hasProducts ? productsLabel : null,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          onPressed: () => Navigator.of(context).pop(false),
                          icon: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 23,
                              color: Color(0xFF323D46),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openProducts(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route?.isCurrent != true) return;

    Navigator.of(context).pop(true);
    if (!parentContext.mounted) return;
    parentContext.router.push(
      AllProductsRoute(
        title: parentContext.localizations.products,
        initialParams: ProductParams(page: 1, ids: banner.ids),
        fromHome: true,
      ),
    );
  }
}
