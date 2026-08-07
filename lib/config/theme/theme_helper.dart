import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/extensions/color_extensions.dart';
import '../../core/utils/api_config.dart';
import '../../core/utils/app_strings.dart';

class ThemeHelper {
  static const double inputRadius = 16;
  static const double cardRadius = 20;
  static const double buttonRadius = 16;

  OutlineInputBorder buildBorder() {
    return const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.transparent),
    );
  }

  OutlineInputBorder buildMainTffBorder({
    required BuildContext context,
    double width = 1,
    Color? color,
  }) {
    return OutlineInputBorder(
      borderSide: BorderSide(
        color: color ?? context.colorScheme.outline,
        width: width,
      ),
      borderRadius: BorderRadius.all(Radius.circular(inputRadius.r)),
    );
  }

  OutlineInputBorder buildFocusedTffBorder({required BuildContext context}) {
    return OutlineInputBorder(
      borderSide: BorderSide(
        color: context.colorScheme.primary,
        width: 1.5,
      ),
      borderRadius: BorderRadius.all(Radius.circular(inputRadius.r)),
    );
  }

  OutlineInputBorder buildErrorBorder({BuildContext? context}) {
    final color = context?.colorScheme.error ?? const Color(0xFFFF6B6B);
    return OutlineInputBorder(
      borderSide: BorderSide(color: color, width: 1.5),
      borderRadius: BorderRadius.all(Radius.circular(inputRadius.r)),
    );
  }

  TextStyle customCategoryTextStyle({
    required BuildContext context,
    double? size,
  }) =>
      TextStyle(
        fontSize: size ?? 8.sp,
        fontWeight: FontWeight.w600,
        color: context.colorScheme.tertiary,
      );

  TextStyle mainTFFTextStyle(
    BuildContext context, {
    Color? color,
    bool isEnabled = true,
  }) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
        fontFamily: AppStrings.arabicFont,
        overflow: TextOverflow.ellipsis,
        fontWeight: FontWeight.w500,
        color: color ?? context.colorScheme.onSurface,
        fontSize: 14.sp,
      );

  TextStyle hintTFFTextStyle({BuildContext? context, Color? color}) => TextStyle(
        color: color ??
            context?.colorScheme.onSurfaceVariant ??
            const Color(0xFF6B7280),
        fontSize: 13.sp,
        fontWeight: FontWeight.w400,
      );

  TextStyle labelTFFTextStyle(BuildContext context, {bool focused = false}) =>
      TextStyle(
        color: focused
            ? context.colorScheme.primary
            : context.colorScheme.onSurfaceVariant,
        fontSize: focused ? 12.sp : 13.sp,
        fontWeight: FontWeight.w500,
      );

  List<BoxShadow> softShadow(BuildContext context, {double opacity = 0.06}) {
    return [
      BoxShadow(
        color: context.colorScheme.shadow.withValues(alpha: opacity),
        blurRadius: 16,
        offset: const Offset(0, 6),
        spreadRadius: 0,
      ),
    ];
  }

  List<BoxShadow> cardShadow(BuildContext context) {
    return [
      BoxShadow(
        color: context.colorScheme.shadow.withValues(alpha: 0.08),
        blurRadius: 20,
        offset: const Offset(0, 8),
        spreadRadius: 0,
      ),
    ];
  }

  List<BoxShadow> elevatedShadow(BuildContext context) {
    return [
      BoxShadow(
        color: context.colorScheme.primary.withValues(alpha: 0.18),
        blurRadius: 24,
        offset: const Offset(0, 10),
        spreadRadius: 0,
      ),
    ];
  }

  ColorFilter? setUpIconsColor({required BuildContext context}) {
    if (ApiConfig.themeMode == ThemeMode.dark) {
      return ColorFilter.mode(context.colorScheme.onSurface, BlendMode.srcIn);
    }
    return null;
  }
}
