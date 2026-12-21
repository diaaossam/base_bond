import 'banners_model.dart';

/// Normalizes a backend position string safely by trimming whitespace,
/// lowercasing, and converting any whitespace sequence into underscores.
String? normalizeBannerPositionValue(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim().toLowerCase();
  if (trimmed.isEmpty) return null;
  return trimmed.replaceAll(RegExp(r'\s+'), '_');
}

/// Centralized contract for inline dynamic banner (`type: banner`) placements.
enum BannerPosition {
  homeTop('home_top', isHomePosition: true),
  afterSlider('after_slider', isHomePosition: true),
  afterCategories('after_categories', isHomePosition: true),
  afterBrands('after_brands', isHomePosition: true),
  afterFeatured('after_featured', isHomePosition: true),
  afterNewArrival('after_new_arrival', isHomePosition: true),
  afterBestSeller('after_best_seller', isHomePosition: true),
  homeBottom('home_bottom', isHomePosition: true),
  productsTop('products_top', isHomePosition: false),
  offersTop('offers_top', isHomePosition: false);

  const BannerPosition(this.apiValue, {required this.isHomePosition});

  final String apiValue;
  final bool isHomePosition;

  static final Map<String, BannerPosition> _byApiValue = {
    for (final value in BannerPosition.values) value.apiValue: value,
  };

  /// Parses a backend position string into a supported [BannerPosition],
  /// returning `null` if empty or unsupported.
  static BannerPosition? tryParse(String? raw) {
    final normalized = normalizeBannerPositionValue(raw);
    if (normalized == null) return null;
    return _byApiValue[normalized];
  }
}

/// Home banner slots currently mounted in `HomeBody`.
///
/// When a horizontal product section (`featured`, `newArrivals`, `bestSellers`)
/// is empty or unavailable, `HomeProductSectionsState.mountedHomeBannerSlots`
/// excludes its position dynamically so its banners fall back to
/// [BannerPosition.homeBottom] without duplication.
const Set<BannerPosition> activeHomeBannerSlots = {
  BannerPosition.homeTop,
  BannerPosition.afterSlider,
  BannerPosition.afterCategories,
  BannerPosition.afterFeatured,
  BannerPosition.afterNewArrival,
  BannerPosition.afterBestSeller,
  BannerPosition.afterBrands,
  BannerPosition.homeBottom,
};

/// Centralized contract for full-screen interstitial (`type: interstitial`)
/// placements.
enum InterstitialPosition {
  appStart('app_start'),
  homeEntry('home_entry');

  const InterstitialPosition(this.apiValue);

  final String apiValue;

  /// Resolves a backend interstitial position, falling back to [homeEntry]
  /// when empty or unsupported.
  static InterstitialPosition resolve(String? raw) {
    final normalized = normalizeBannerPositionValue(raw);
    return switch (normalized) {
      'app_start' => InterstitialPosition.appStart,
      'home_entry' => InterstitialPosition.homeEntry,
      _ => InterstitialPosition.homeEntry,
    };
  }
}

/// Categorized, eligibility-filtered, deduplicated, and stably-sorted view of
/// banners returned by the banners API.
class BannerCatalog {
  const BannerCatalog({
    required this.sliders,
    required this.popups,
    required this.interstitials,
    required this.inlineBannersByPosition,
  });

  final List<BannersModel> sliders;
  final List<BannersModel> popups;
  final List<BannersModel> interstitials;
  final Map<BannerPosition, List<BannersModel>> inlineBannersByPosition;

  /// Returns inline banners assigned to [position], or an empty list.
  List<BannersModel> bannersFor(BannerPosition position) =>
      inlineBannersByPosition[position] ?? const [];

  factory BannerCatalog.fromBanners(
    List<BannersModel> banners, {
    DateTime? now,
    Set<BannerPosition> mountedHomeSlots = activeHomeBannerSlots,
  }) {
    final referenceNow = now ?? DateTime.now();
    final sliders = <_IndexedBanner>[];
    final popups = <_IndexedBanner>[];
    final interstitials = <_IndexedBanner>[];
    final groupedInline = <BannerPosition, List<_IndexedBanner>>{};

    final seenSliderKeys = <String>{};
    final seenPopupKeys = <String>{};
    final seenInterstitialKeys = <String>{};
    final seenInlineKeys = <String>{};

    for (var i = 0; i < banners.length; i++) {
      final banner = banners[i];
      if (!banner.isEligibleAt(referenceNow)) continue;

      final key = banner.stableKey;
      final indexed = _IndexedBanner(index: i, banner: banner);

      if (banner.isSlider) {
        if (banner.resolvedImageUrl == null) continue;
        if (seenSliderKeys.add(key)) {
          sliders.add(indexed);
        }
      } else if (banner.isPopup) {
        if (seenPopupKeys.add(key)) {
          popups.add(indexed);
        }
      } else if (banner.isInterstitial) {
        if (banner.resolvedImageUrl == null) continue;
        if (seenInterstitialKeys.add(key)) {
          interstitials.add(indexed);
        }
      } else if (banner.isBanner) {
        if (banner.resolvedImageUrl == null) continue;
        if (!seenInlineKeys.add(key)) continue;

        final resolvedPosition = _resolveInlinePosition(
          banner.position,
          mountedHomeSlots: mountedHomeSlots,
        );
        groupedInline.putIfAbsent(resolvedPosition, () => []).add(indexed);
      }
    }

    return BannerCatalog(
      sliders: _sortStable(sliders),
      popups: _sortStable(popups),
      interstitials: _sortStable(interstitials),
      inlineBannersByPosition: {
        for (final entry in groupedInline.entries)
          entry.key: _sortStable(entry.value),
      },
    );
  }

  static BannerPosition _resolveInlinePosition(
    String? rawPosition, {
    required Set<BannerPosition> mountedHomeSlots,
  }) {
    final parsed = BannerPosition.tryParse(rawPosition);
    if (parsed == null) {
      return BannerPosition.homeBottom;
    }
    if (!parsed.isHomePosition) {
      return parsed;
    }
    if (mountedHomeSlots.contains(parsed)) {
      return parsed;
    }
    return BannerPosition.homeBottom;
  }

  static List<BannersModel> _sortStable(List<_IndexedBanner> items) {
    if (items.length <= 1) {
      return items.map((item) => item.banner).toList(growable: false);
    }
    items.sort((a, b) {
      final orderCompare = a.banner.sortableDisplayOrder.compareTo(
        b.banner.sortableDisplayOrder,
      );
      if (orderCompare != 0) return orderCompare;
      return a.index.compareTo(b.index);
    });
    return items.map((item) => item.banner).toList(growable: false);
  }
}

class _IndexedBanner {
  const _IndexedBanner({required this.index, required this.banner});

  final int index;
  final BannersModel banner;
}
