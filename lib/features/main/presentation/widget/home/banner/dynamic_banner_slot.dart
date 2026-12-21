import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/main/presentation/cubit/banner/banners_cubit.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shimmer/shimmer.dart';

import 'banner_navigation.dart';

/// Sliver wrapper around [BannerSlot] for seamless integration inside
/// [CustomScrollView]s such as Home, Products, or Offers screens.
///
/// Renders nothing (zero spacing) when no eligible inline banners exist for
/// [position].
class SliverBannerSlot extends StatelessWidget {
  const SliverBannerSlot({
    super.key,
    required this.position,
    this.banners,
    this.mountedHomeSlots = activeHomeBannerSlots,
    this.padding,
    this.spacing = 12,
    this.borderRadius = 16,
    this.now,
  });

  final BannerPosition position;
  final List<BannersModel>? banners;
  final Set<BannerPosition> mountedHomeSlots;
  final EdgeInsetsGeometry? padding;
  final double spacing;
  final double borderRadius;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: BannerSlot(
        position: position,
        banners: banners,
        mountedHomeSlots: mountedHomeSlots,
        padding: padding,
        spacing: spacing,
        borderRadius: borderRadius,
        now: now,
      ),
    );
  }
}

/// Reusable inline banner placement widget for `type: banner` items.
///
/// Supports all Home positions (`home_top`, `after_slider`, `after_categories`,
/// `after_brands`, `after_featured`, `after_new_arrival`, `after_best_seller`,
/// `home_bottom`) as well as non-Home reusable positions (`products_top`,
/// `offers_top`).
///
/// Multiple banners sharing the same position stack vertically with consistent
/// spacing rather than turning into a carousel.
class BannerSlot extends StatelessWidget {
  const BannerSlot({
    super.key,
    required this.position,
    this.banners,
    this.mountedHomeSlots = activeHomeBannerSlots,
    this.padding,
    this.spacing = 12,
    this.borderRadius = 16,
    this.now,
  });

  final BannerPosition position;
  final List<BannersModel>? banners;
  final Set<BannerPosition> mountedHomeSlots;
  final EdgeInsetsGeometry? padding;
  final double spacing;
  final double borderRadius;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    if (banners != null) {
      final slotBanners = _selectSlotBanners(banners!);
      return _BannerSlotColumn(
        position: position,
        banners: slotBanners,
        padding: padding,
        spacing: spacing,
        borderRadius: borderRadius,
      );
    }

    return BlocSelector<BannersCubit, BaseState<List<BannersModel>>,
        _BannerSlotSelection>(
      selector: (state) =>
          _BannerSlotSelection(_selectSlotBanners(state.data ?? const [])),
      builder: (context, selection) {
        return _BannerSlotColumn(
          position: position,
          banners: selection.banners,
          padding: padding,
          spacing: spacing,
          borderRadius: borderRadius,
        );
      },
    );
  }

  List<BannersModel> _selectSlotBanners(List<BannersModel> rawBanners) {
    if (rawBanners.isEmpty) return const [];
    final catalog = BannerCatalog.fromBanners(
      rawBanners,
      now: now,
      mountedHomeSlots: mountedHomeSlots,
    );
    return catalog.bannersFor(position);
  }
}

class _BannerSlotColumn extends StatefulWidget {
  const _BannerSlotColumn({
    required this.position,
    required this.banners,
    required this.padding,
    required this.spacing,
    required this.borderRadius,
  });

  final BannerPosition position;
  final List<BannersModel> banners;
  final EdgeInsetsGeometry? padding;
  final double spacing;
  final double borderRadius;

  @override
  State<_BannerSlotColumn> createState() => _BannerSlotColumnState();
}

class _BannerSlotColumnState extends State<_BannerSlotColumn> {
  final Set<String> _failedKeys = <String>{};

  String _failureKey(BannersModel banner) =>
      '${banner.stableKey}|${banner.resolvedImageUrl ?? ''}';

  @override
  void didUpdateWidget(covariant _BannerSlotColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.banners, widget.banners)) {
      final activeKeys = widget.banners.map(_failureKey).toSet();
      _failedKeys.removeWhere((key) => !activeKeys.contains(key));
    }
  }

  void _markFailed(String key) {
    if (!mounted || _failedKeys.contains(key)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _failedKeys.contains(key)) return;
      setState(() => _failedKeys.add(key));
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.banners
        .where((banner) => !_failedKeys.contains(_failureKey(banner)))
        .toList(growable: false);

    if (visible.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding:
          widget.padding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        key: ValueKey('banner_slot_${widget.position.apiValue}'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) SizedBox(height: widget.spacing),
            DynamicBannerCard(
              key: ValueKey('dynamic_banner_${visible[i].stableKey}'),
              banner: visible[i],
              borderRadius: widget.borderRadius,
              onImageError: () => _markFailed(_failureKey(visible[i])),
            ),
          ],
        ],
      ),
    );
  }
}

/// Renders a single responsive inline promotional banner with preserved aspect
/// ratio, rounded corners, image caching, shimmer loading placeholder, error
/// handling, and tap redirect support.
class DynamicBannerCard extends StatefulWidget {
  const DynamicBannerCard({
    super.key,
    required this.banner,
    this.borderRadius = 16,
    this.onImageError,
  });

  final BannersModel banner;
  final double borderRadius;
  final VoidCallback? onImageError;

  @override
  State<DynamicBannerCard> createState() => _DynamicBannerCardState();
}

class _DynamicBannerCardState extends State<DynamicBannerCard> {
  bool _isNavigating = false;
  bool _imageFailed = false;

  @override
  void didUpdateWidget(covariant DynamicBannerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.banner.resolvedImageUrl != widget.banner.resolvedImageUrl) {
      _imageFailed = false;
    }
  }

  Future<void> _handleTap() async {
    if (_isNavigating || !mounted) return;
    if (BannerLink.resolve(widget.banner) == null) return;

    _isNavigating = true;
    try {
      await openBannerLink(context, widget.banner);
    } finally {
      if (mounted) {
        _isNavigating = false;
      }
    }
  }

  void _handleImageError() {
    if (!_imageFailed) {
      _imageFailed = true;
      widget.onImageError?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.banner.resolvedImageUrl;
    if (imageUrl == null || _imageFailed) {
      return const SizedBox.shrink();
    }

    final link = BannerLink.resolve(widget.banner);
    final radius = BorderRadius.circular(widget.borderRadius);
    final label = widget.banner.title?.trim();

    return Semantics(
      button: link != null,
      image: true,
      label: label != null && label.isNotEmpty ? label : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.shadow.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: link == null ? null : _handleTap,
              child: _DynamicBannerArtwork(
                imageUrl: imageUrl,
                borderRadius: radius,
                onError: _handleImageError,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DynamicBannerArtwork extends StatelessWidget {
  const _DynamicBannerArtwork({
    required this.imageUrl,
    required this.borderRadius,
    required this.onError,
  });

  final String imageUrl;
  final BorderRadius borderRadius;
  final VoidCallback onError;

  @override
  Widget build(BuildContext context) {
    final placeholder = _BannerLoadingPlaceholder(borderRadius: borderRadius);

    if (Uri.tryParse(imageUrl)?.path.toLowerCase().endsWith('.svg') == true) {
      return SvgPicture.network(
        imageUrl,
        width: double.infinity,
        fit: BoxFit.fitWidth,
        placeholderBuilder: (_) => placeholder,
        errorBuilder: (_, error, stackTrace) {
          onError();
          return const SizedBox.shrink();
        },
        excludeFromSemantics: true,
      );
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Image(
      image: CachedNetworkImageProvider(imageUrl),
      width: double.infinity,
      fit: BoxFit.fitWidth,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || reduceMotion) {
          return frame == null ? placeholder : child;
        }
        if (frame == null) return placeholder;
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          builder: (context, opacity, child) =>
              Opacity(opacity: opacity, child: child),
          child: child,
        );
      },
      errorBuilder: (_, error, stackTrace) {
        onError();
        return const SizedBox.shrink();
      },
    );
  }
}

class _BannerSlotSelection {
  const _BannerSlotSelection(this.banners);

  final List<BannersModel> banners;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! _BannerSlotSelection) return false;
    if (banners.length != other.banners.length) return false;
    for (var i = 0; i < banners.length; i++) {
      final a = banners[i];
      final b = other.banners[i];
      if (a.stableKey != b.stableKey ||
          a.resolvedImageUrl != b.resolvedImageUrl ||
          a.redirectType != b.redirectType ||
          a.redirectId != b.redirectId ||
          a.redirectUrl != b.redirectUrl ||
          a.redirectPath != b.redirectPath ||
          a.title != b.title) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(
    banners.map(
      (b) => Object.hash(
        b.stableKey,
        b.resolvedImageUrl,
        b.redirectType,
        b.redirectId,
        b.redirectUrl,
        b.redirectPath,
        b.title,
      ),
    ),
  );
}

class _BannerLoadingPlaceholder extends StatelessWidget {
  const _BannerLoadingPlaceholder({required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 16 / 6,
      child: Shimmer.fromColors(
        baseColor: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
        highlightColor: scheme.surfaceContainerLowest,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: borderRadius,
          ),
        ),
      ),
    );
  }
}
