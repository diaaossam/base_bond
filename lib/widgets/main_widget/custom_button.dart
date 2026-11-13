import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/theme/theme_helper.dart';
import '../../core/extensions/color_extensions.dart';
import '../../core/utils/app_size.dart';
import 'app_text.dart';
import '../loading/modern_button_loading.dart';

enum CustomButtonType { normal, outline, text }

class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.press,
    this.type = CustomButtonType.normal,
    this.textSize,
    this.isActive = true,
    this.iconData,
    this.iconColor,
    this.width,
    this.radius,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.height,
  });

  const CustomButton.outline({
    super.key,
    required this.text,
    required this.press,
    this.textSize,
    this.isActive = true,
    this.iconData,
    this.iconColor,
    this.width,
    this.radius,
    this.isLoading = false,
    this.height,
    this.textColor,
    this.backgroundColor,
    this.borderColor,
  }) : type = CustomButtonType.outline;

  const CustomButton.text({
    super.key,
    required this.text,
    required this.press,
    this.textSize,
    this.isActive = true,
    this.iconData,
    this.iconColor,
    this.width,
    this.radius,
    this.isLoading = false,
    this.height,
    this.textColor,
  }) : backgroundColor = null,
       borderColor = null,
       type = CustomButtonType.text;

  final String? text;
  final CustomButtonType type;
  final VoidCallback press;
  final double? width;
  final double? height;
  final double? textSize;
  final bool isActive;
  final double? radius;

  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final Color? borderColor;

  final IconData? iconData;
  final bool isLoading;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final radius = (widget.radius ?? ThemeHelper.buttonRadius).r;
    final isDisabled = (!widget.isActive) || widget.isLoading;

    return AbsorbPointer(
      absorbing: isDisabled,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.press,
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: widget.isActive ? 1 : 0.5,
            duration: const Duration(milliseconds: 150),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: widget.width ?? double.infinity,
              height: widget.height == null
                  ? getProportionateScreenHeight(52)
                  : getProportionateScreenHeight(widget.height!),
              decoration: BoxDecoration(
                border: _getBorder(context),
                color: _getBackgroundColor(context),
                borderRadius: BorderRadius.circular(radius),
                boxShadow: widget.type == CustomButtonType.normal &&
                        !widget.isLoading
                    ? [
                        BoxShadow(
                          color: (widget.backgroundColor ??
                                  context.colorScheme.primary)
                              .withValues(alpha: 0.28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: widget.isLoading
                  ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(5.r),
                        child: MorphingLoading(
                          color: _getLoadingColor(context),
                          size: 28,
                        ),
                      ),
                    )
                  : Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.iconData != null) ...[
                            Icon(
                              widget.iconData,
                              color: widget.iconColor ??
                                  _getTextColor(context),
                              size: 18.sp,
                            ),
                            SizedBox(width: 8.w),
                          ],
                          AppText(
                            text: widget.text!,
                            color: _getTextColor(context),
                            fontWeight: FontWeight.w700,
                            textSize: widget.textSize ?? 12,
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

  Color _getBackgroundColor(BuildContext context) {
    switch (widget.type) {
      case CustomButtonType.normal:
        return widget.backgroundColor ?? context.colorScheme.primary;
      case CustomButtonType.outline:
        return widget.backgroundColor ?? Colors.transparent;
      case CustomButtonType.text:
        return Colors.transparent;
    }
  }

  Color _getTextColor(BuildContext context) {
    switch (widget.type) {
      case CustomButtonType.normal:
        return widget.textColor ?? context.colorScheme.onPrimary;
      case CustomButtonType.outline:
        return widget.textColor ?? context.colorScheme.primary;
      case CustomButtonType.text:
        return widget.textColor ?? context.colorScheme.primary;
    }
  }

  BoxBorder? _getBorder(BuildContext context) {
    switch (widget.type) {
      case CustomButtonType.normal:
        return null;
      case CustomButtonType.outline:
        return Border.all(
          color: widget.borderColor ?? context.colorScheme.primary,
          width: 1.5,
        );
      case CustomButtonType.text:
        return null;
    }
  }

  Color _getLoadingColor(BuildContext context) {
    switch (widget.type) {
      case CustomButtonType.normal:
        return context.colorScheme.onPrimary;
      case CustomButtonType.outline:
      case CustomButtonType.text:
        return context.colorScheme.primary;
    }
  }
}
