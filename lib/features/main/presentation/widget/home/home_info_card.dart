import 'package:animate_do/animate_do.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeInfoCard extends StatelessWidget {
  const HomeInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FadeIn(
      duration: const Duration(milliseconds: 400),
      child: Container(
        margin: EdgeInsets.only(top: 40.h),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: AppImage.asset(
            Assets.images.logo.path,
            width: 78.w,
            height: 78.h,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
