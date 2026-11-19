import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:flutter/material.dart';

import 'popup_campaign_artwork.dart';
import 'popup_campaign_content.dart';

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
      barrierColor: Colors.black.withValues(alpha: 0.68),
      transitionDuration: Duration(milliseconds: reduceMotion ? 0 : 360),
      pageBuilder: (_, animation, secondaryAnimation) =>
          HomeBannerPopupDialog(banner: banner, parentContext: context),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final progress = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: progress,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1).animate(progress),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(progress),
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final heroColor = scheme.brightness == Brightness.dark
        ? Color.lerp(scheme.primary, Colors.black, 0.62)!
        : scheme.primary;
    final hasAction = banner.ids != null && banner.ids!.isNotEmpty;
    final image = banner.imageUrl?.trim().isNotEmpty == true
        ? banner.imageUrl!.trim()
        : banner.image?.trim() ?? '';

    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: LayoutBuilder(
            builder: (context, constraints) => Material(
              color: heroColor,
              elevation: 24,
              shadowColor: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(32),
              clipBehavior: Clip.antiAlias,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      heroColor,
                      Color.lerp(heroColor, Colors.black, 0.42)!,
                    ],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        24,
                        10,
                        10,
                        4,
                      ),
                      child: Row(
                        children: [
                          ExcludeSemantics(
                            child: Image.asset(
                              'assets/images/logo_white.png',
                              width: 76,
                              height: 34,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).closeButtonTooltip,
                            onPressed: () => Navigator.of(
                              context,
                              rootNavigator: true,
                            ).pop(false),
                            style: IconButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.12,
                              ),
                              minimumSize: const Size(48, 48),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 22),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            PopupCampaignEntrance(
                              start: 0.05,
                              child: PopupCampaignArtwork(
                                image: image,
                                height: (constraints.maxHeight * 0.30).clamp(
                                  100.0,
                                  240.0,
                                ),
                              ),
                            ),
                            if (banner.title?.trim().isNotEmpty == true) ...[
                              const SizedBox(height: 22),
                              PopupCampaignEntrance(
                                start: 0.12,
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    banner.title!.trim(),
                                    textAlign: TextAlign.start,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (banner.description?.trim().isNotEmpty ==
                                true) ...[
                              const SizedBox(height: 18),
                              PopupCampaignEntrance(
                                start: 0.2,
                                child: PopupCampaignOffer(
                                  description: banner.description!.trim(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (hasAction)
                      PopupCampaignEntrance(
                        start: 0.28,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainer,
                            border: Border(
                              top: BorderSide(
                                color: scheme.outline.withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                          child: PopupCampaignAction(
                            label: context.localizations.products,
                            onPressed: () => _openProducts(context),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openProducts(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop(true);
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
