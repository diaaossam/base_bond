import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/main/data/models/banners_model.dart';
import 'package:bond/features/product/data/models/request/product_params.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final parentContext = context;
    return showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Home banner popup',
      barrierColor: Colors.black.withValues(alpha: 0.62),
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (context, animation, secondaryAnimation) {
        return HomeBannerPopupDialog(
          banner: banner,
          parentContext: parentContext,
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final fadeAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final scaleAnimation = Tween<double>(begin: 0.94, end: 1).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        );
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(fadeAnimation);

        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(
            position: slideAnimation,
            child: ScaleTransition(scale: scaleAnimation, child: child),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAction = banner.ids != null && banner.ids!.isNotEmpty;
    final image = _imageUrl;

    return Center(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 430.w),
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 34,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        children: [
                          if (image.isNotEmpty)
                            AspectRatio(
                              aspectRatio: 1.45,
                              child: AppImage.network(
                                remoteImage: image,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            )
                          else
                            SizedBox(width: double.infinity, height: 52.h),
                          PositionedDirectional(
                            top: 12.h,
                            end: 12.w,
                            child: _CloseButton(
                              onTap: () => Navigator.of(
                                context,
                                rootNavigator: true,
                              ).pop(false),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 20.h),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_hasText(banner.title)) ...[
                              AppText.title(
                                text: banner.title!,
                                align: TextAlign.center,
                                textSize: 15,
                                maxLines: 2,
                                fontWeight: FontWeight.w700,
                              ),
                              10.verticalSpace,
                            ],
                            if (_hasText(banner.description)) ...[
                              AppText.body(
                                text: banner.description!,
                                align: TextAlign.center,
                                textSize: 11,
                                maxLines: 4,
                                color: context.colorScheme.shadow,
                              ),
                              20.verticalSpace,
                            ],
                            if (hasAction)
                              CustomButton(
                                text: context.localizations.products,
                                press: () => _openProducts(context),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String get _imageUrl {
    if (_hasText(banner.imageUrl)) {
      return banner.imageUrl!;
    }
    return banner.image ?? '';
  }

  bool _hasText(String? value) => value?.trim().isNotEmpty ?? false;

  void _openProducts(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop(true);
    if (!parentContext.mounted) {
      return;
    }

    parentContext.router.push(
      AllProductsRoute(
        title: parentContext.localizations.products,
        initialParams: ProductParams(page: 1, ids: banner.ids),
        fromHome: true,
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        width: 36.w,
        height: 36.w,
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainer.withValues(alpha: 0.88),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.close_rounded,
          color: context.colorScheme.onSurface,
          size: 20.sp,
        ),
      ),
    );
  }
}
