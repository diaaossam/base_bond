import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/main_widget/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../core/extensions/color_extensions.dart';

class MobileNumberField extends StatelessWidget {
  final String? name;
  final String? title;
  final String? data;
  final bool isRequired;

  const MobileNumberField({
    super.key,
    this.name,
    this.title,
    this.data,
    this.isRequired = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: CustomTextFormField(
        initialValue: data,
        inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'^0+'))],
        textDirection: TextDirection.ltr,
        validator: isRequired
            ? FormBuilderValidators.compose([
                FormBuilderValidators.phoneNumber(
                  errorText: context.localizations.validation,
                ),
                FormBuilderValidators.required(
                  errorText: context.localizations.validation,
                ),
              ])
            : null,
        name: name ?? 'phone',
        hintText: context.localizations.phoneNumber,
        prefixIconConstraints: BoxConstraints(
          maxHeight: 44.h,
          minHeight: 10.h,
          minWidth: 88.w,
        ),
        keyboardType: TextInputType.phone,
        maxLength: 10,
        prefixIcon: Container(
          margin: EdgeInsetsDirectional.only(start: 8.w, end: 4.w),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppImage.asset(Assets.icons.egypt, size: 18.h),
              SizedBox(width: 6.w),
              AppText(
                text: "+20",
                fontWeight: FontWeight.w600,
                textSize: 13,
                color: scheme.onSurface,
              ),
            ],
          ),
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        suffixIcon: Padding(
          padding: EdgeInsets.all(12.w),
          child: AppImage.asset(
            Assets.icons.phone,
            size: 18.r,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
