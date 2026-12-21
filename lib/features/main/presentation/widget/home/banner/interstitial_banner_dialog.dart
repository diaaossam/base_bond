import 'dart:async';

import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'banner_navigation.dart';

/// Preloads an interstitial promotional image before displaying the full-screen
/// modal so invalid or failing images can be skipped safely without flashing
/// an empty or broken overlay.
Future<bool> preloadInterstitialImage(
  BuildContext context,
  String imageUrl,
) async {
  if (!context.mounted) return false;
  final uri = Uri.tryParse(imageUrl);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return false;
  }

  if (uri.path.toLowerCase().endsWith('.svg')) {
    try {
      final loader = SvgNetworkLoader(imageUrl);
      await svg.cache.putIfAbsent(
        loader.cacheKey(context),
        () => loader.loadBytes(context),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  final completer = Completer<bool>();
  final provider = CachedNetworkImageProvider(imageUrl);
  final configuration = createLocalImageConfiguration(context);
  final stream = provider.resolve(configuration);
  late final ImageStreamListener listener;
  Timer? timeoutTimer;

  void finish(bool loaded) {
    timeoutTimer?.cancel();
    stream.removeListener(listener);
    if (!completer.isCompleted) {
      completer.complete(loaded);
    }
  }

  listener = ImageStreamListener(
    (imageInfo, synchronousCall) {
      imageInfo.dispose();
      finish(true);
    },
    onError: (exception, stackTrace) {
      finish(false);
    },
  );

  timeoutTimer = Timer(const Duration(seconds: 6), () => finish(false));
  stream.addListener(listener);
  return completer.future;
}

/// Full-screen, dismissible promotional interstitial experience for
/// `type: interstitial` banners.
///
/// - Displays portrait and landscape artwork without distortion or cropping.
/// - Provides an immediately accessible close button respecting [SafeArea] and
///   RTL/LTR directionality.
/// - Supports smooth entrance/exit transitions and system back navigation.
/// - Dismisses safely before executing [openBannerLink] on tap.
class InterstitialBannerDialog extends StatefulWidget {
  const InterstitialBannerDialog({
    super.key,
    required this.banner,
    required this.parentContext,
    this.onNavigate,
  });

  final BannersModel banner;
  final BuildContext parentContext;
  final Future<bool> Function(BuildContext context, BannersModel banner)?
  onNavigate;

  static Future<bool?> show({
    required BuildContext context,
    required BannersModel banner,
    Future<bool> Function(BuildContext context, BannersModel banner)?
    onNavigate,
  }) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.88),
      transitionDuration: Duration(milliseconds: reduceMotion ? 0 : 280),
      pageBuilder: (_, animation, secondaryAnimation) =>
          InterstitialBannerDialog(
            banner: banner,
            parentContext: context,
            onNavigate: onNavigate,
          ),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        if (reduceMotion) return child;
        final progress = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: progress,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(progress),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<InterstitialBannerDialog> createState() =>
      _InterstitialBannerDialogState();
}

class _InterstitialBannerDialogState extends State<InterstitialBannerDialog> {
  bool _isClosing = false;

  void _dismiss([bool result = false]) {
    if (_isClosing || !mounted) return;
    final route = ModalRoute.of(context);
    if (route?.isCurrent != true) return;

    _isClosing = true;
    Navigator.of(context).pop(result);
  }

  void _handleArtworkTap() {
    if (_isClosing || !mounted) return;
    final route = ModalRoute.of(context);
    if (route?.isCurrent != true) return;
    if (BannerLink.resolve(widget.banner) == null) return;

    _isClosing = true;
    Navigator.of(context).pop(true);

    if (!widget.parentContext.mounted) return;
    final navigate = widget.onNavigate ?? openBannerLink;
    navigate(widget.parentContext, widget.banner);
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.banner.resolvedImageUrl;
    if (imageUrl == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _dismiss(false));
      return const SizedBox.shrink();
    }

    final hasLink = BannerLink.resolve(widget.banner) != null;
    final title = widget.banner.title?.trim();

    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Semantics(
                  button: hasLink,
                  image: true,
                  label: title != null && title.isNotEmpty ? title : null,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: hasLink ? _handleArtworkTap : null,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _InterstitialArtwork(
                        imageUrl: imageUrl,
                        onError: () => _dismiss(false),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 8,
              end: 8,
              child: IconButton(
                key: const ValueKey('interstitial_close_button'),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                onPressed: () => _dismiss(false),
                icon: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InterstitialArtwork extends StatelessWidget {
  const _InterstitialArtwork({
    required this.imageUrl,
    required this.onError,
  });

  final String imageUrl;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context) {
    if (Uri.tryParse(imageUrl)?.path.toLowerCase().endsWith('.svg') == true) {
      return SvgPicture.network(
        imageUrl,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (_, error, stackTrace) {
          WidgetsBinding.instance.addPostFrameCallback((_) => onError());
          return const SizedBox.shrink();
        },
      );
    }

    return Image(
      image: CachedNetworkImageProvider(imageUrl),
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (_, error, stackTrace) {
        WidgetsBinding.instance.addPostFrameCallback((_) => onError());
        return const SizedBox.shrink();
      },
    );
  }
}
