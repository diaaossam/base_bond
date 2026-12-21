import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/features/main/data/models/banner_positions.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:flutter/material.dart';

import 'home_banner_popup_dialog.dart';
import 'interstitial_banner_dialog.dart';

typedef BannerPopupPresenter = Future<bool?> Function(
  BuildContext context,
  BannersModel banner,
);

typedef BannerInterstitialPresenter = Future<bool?> Function(
  BuildContext context,
  BannersModel banner,
);

typedef BannerImagePreloader = Future<bool> Function(
  BuildContext context,
  String imageUrl,
);

/// Coordinates promotional overlay presentation (`popup` and `interstitial`)
/// across an app session so overlays never overlap, popups keep priority,
/// interstitials appear at most once per session, and critical flows are never
/// interrupted.
class BannerPresentationCoordinator {
  BannerPresentationCoordinator({
    BannerPopupPresenter? popupPresenter,
    BannerInterstitialPresenter? interstitialPresenter,
    BannerImagePreloader? imagePreloader,
    DateTime Function()? clock,
  }) : _popupPresenter = popupPresenter ?? _defaultPopupPresenter,
       _interstitialPresenter =
           interstitialPresenter ?? _defaultInterstitialPresenter,
       _imagePreloader = imagePreloader ?? preloadInterstitialImage,
       _clock = clock ?? DateTime.now;

  static final BannerPresentationCoordinator instance =
      BannerPresentationCoordinator();

  final BannerPopupPresenter _popupPresenter;
  final BannerInterstitialPresenter _interstitialPresenter;
  final BannerImagePreloader _imagePreloader;
  final DateTime Function() _clock;

  final Set<String> _shownPopupKeys = <String>{};
  bool _isPresenting = false;
  bool _interstitialConsumedThisSession = false;

  bool get isPresenting => _isPresenting;
  bool get hasShownInterstitialThisSession => _interstitialConsumedThisSession;

  /// Handles eligible promotional overlays for a Home presentation opportunity.
  ///
  /// - Preserves existing popup priority and frequency rules.
  /// - Never shows a popup and interstitial simultaneously.
  /// - Never shows an interstitial immediately after a popup is dismissed
  ///   (defers to a later eligible Home entry or skips for the session).
  /// - Shows at most one interstitial per app session when [allowInterstitial]
  ///   is `true`.
  Future<void> handleHomeBanners({
    required BuildContext context,
    required List<BannersModel> banners,
    required bool allowInterstitial,
    bool Function()? isHostReady,
  }) async {
    if (_isPresenting || banners.isEmpty || !context.mounted) return;
    if (!_canPresentInContext(context, isHostReady: isHostReady)) return;

    final catalog = BannerCatalog.fromBanners(banners, now: _clock());
    final pendingPopups = catalog.popups
        .where((popup) => !_shownPopupKeys.contains(popup.stableKey))
        .toList(growable: false);

    if (pendingPopups.isNotEmpty) {
      await _presentPopups(
        context: context,
        popups: pendingPopups,
        isHostReady: isHostReady,
      );
      // Do not immediately show an interstitial after popup dismissal;
      // defer to a later eligible Home entry (or skip for this session).
      return;
    }

    if (!allowInterstitial || _interstitialConsumedThisSession) {
      return;
    }

    if (catalog.interstitials.isEmpty) {
      return;
    }

    await _presentInterstitial(
      context: context,
      candidates: catalog.interstitials,
      isHostReady: isHostReady,
    );
  }

  Future<void> _presentPopups({
    required BuildContext context,
    required List<BannersModel> popups,
    bool Function()? isHostReady,
  }) async {
    _isPresenting = true;
    try {
      for (final popup in popups) {
        if (!context.mounted ||
            !_canPresentInContext(context, isHostReady: isHostReady)) {
          break;
        }
        _shownPopupKeys.add(popup.stableKey);
        final navigated = await _popupPresenter(context, popup);
        if (navigated == true) {
          break;
        }
      }
    } finally {
      _isPresenting = false;
    }
  }

  Future<void> _presentInterstitial({
    required BuildContext context,
    required List<BannersModel> candidates,
    bool Function()? isHostReady,
  }) async {
    _isPresenting = true;
    try {
      for (final candidate in candidates) {
        if (_interstitialConsumedThisSession ||
            !context.mounted ||
            !_canPresentInContext(context, isHostReady: isHostReady)) {
          break;
        }

        final imageUrl = candidate.resolvedImageUrl;
        if (imageUrl == null) continue;

        final loaded = await _imagePreloader(context, imageUrl);
        if (!loaded) continue;

        if (_interstitialConsumedThisSession ||
            !context.mounted ||
            !_canPresentInContext(context, isHostReady: isHostReady)) {
          break;
        }

        _interstitialConsumedThisSession = true;
        await _interstitialPresenter(context, candidate);
        break;
      }
    } finally {
      _isPresenting = false;
    }
  }

  bool _canPresentInContext(
    BuildContext context, {
    bool Function()? isHostReady,
  }) {
    if (!context.mounted) return false;
    if (isHostReady != null && !isHostReady()) return false;

    final route = ModalRoute.of(context);
    if (route != null && !route.isCurrent) return false;

    final tabsRouter = TabsRouterScope.of(context)?.controller;
    if (tabsRouter != null && tabsRouter.current.name != HomeRoute.name) {
      return false;
    }

    return true;
  }

  @visibleForTesting
  void reset() {
    _shownPopupKeys.clear();
    _isPresenting = false;
    _interstitialConsumedThisSession = false;
  }

  static Future<bool?> _defaultPopupPresenter(
    BuildContext context,
    BannersModel banner,
  ) {
    return HomeBannerPopupDialog.show(context: context, banner: banner);
  }

  static Future<bool?> _defaultInterstitialPresenter(
    BuildContext context,
    BannersModel banner,
  ) {
    return InterstitialBannerDialog.show(context: context, banner: banner);
  }
}
