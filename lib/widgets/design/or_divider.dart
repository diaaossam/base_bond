import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrDivider extends StatelessWidget {
  final String text;

  const OrDivider({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final lineColor = context.colorScheme.outlineVariant;

    return Row(
      children: [
        Expanded(
          child: Divider(
            color: lineColor,
            thickness: 1,
            height: 1,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: AppText(
            text: text,
            textSize: 12,
            fontWeight: FontWeight.w600,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Divider(
            color: lineColor,
            thickness: 1,
            height: 1,
          ),
        ),
      ],
    );
  }
}
