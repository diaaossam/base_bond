import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/features/settings/presentation/widgets/settings_helper.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _brandHeight = 84.0;
const _controlHeight = 50.0;
const _controlsTop = 4.0;
const _controlsBottom = 16.0;
const _controlsHeight = _controlsTop + _controlHeight + _controlsBottom;
const _headerHeight = _brandHeight + _controlsHeight;
const _overlayStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

class MainTabAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainTabAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(_headerHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: _brandHeight,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: _overlayStyle,
      flexibleSpace: const _MainTabBackdrop(),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(_controlsHeight),
        child: _MainTabActions(),
      ),
    );
  }
}

class MainTabSliverAppBar extends StatelessWidget {
  const MainTabSliverAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      toolbarHeight: 0,
      expandedHeight: _headerHeight,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: _overlayStyle,
      flexibleSpace: const _MainTabBackdrop(),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(_controlsHeight),
        child: _MainTabActions(),
      ),
    );
  }
}

class _MainTabBackdrop extends StatelessWidget {
  const _MainTabBackdrop();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = scheme.brightness == Brightness.dark
        ? Color.lerp(scheme.primary, Colors.black, 0.56)!
        : scheme.primary;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color.lerp(primary, Colors.black, 0.25)!,
            primary,
            Color.lerp(primary, Colors.white, 0.17)!,
          ],
          stops: const [0, 0.5, 1],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top,
          bottom: _controlsHeight,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => Opacity(
            opacity: (constraints.maxHeight / _brandHeight).clamp(0.0, 1.0),
            child: Center(
              child: AppImage.asset(
                Assets.images.logoWhite.path,
                width: 72,
                height: 72,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MainTabActions extends StatelessWidget {
  const _MainTabActions();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, _controlsTop, 16, _controlsBottom),
      child: SizedBox(
        height: _controlHeight,
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, _controlHeight),
                  backgroundColor: scheme.surfaceContainer,
                  foregroundColor: scheme.onSurface,
                  padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 12, 0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => context.router.push(
                  AllProductsRoute(
                    title: context.localizations.products,
                    initialParams: const ProductParams(page: 1),
                    fromHome: true,
                  ),
                ),
                child: Row(
                  children: [
                    AppImage.asset(
                      Assets.icons.searchNormal,
                      size: 20,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.localizations.searchHint.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              tooltip: context.localizations.notifications,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(_controlHeight),
                backgroundColor: Colors.white.withValues(alpha: 0.12),
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => _openNotifications(context),
              icon: AppImage.asset(
                Assets.icons.notification,
                size: 22,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openNotifications(BuildContext context) {
    if (ApiConfig.isGuest == true) {
      SettingsHelper().showGuestDialog(context);
      return;
    }
    context.router.push(NotificationsRoute());
  }
}
