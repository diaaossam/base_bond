import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeInfoCard extends StatelessWidget {
  const HomeInfoCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 55.h),
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.circular(16),
        child: AppImage.asset(
            Assets.images.logo.path,
            width: 100.w,
            height: 100.h,
          ),
      ),
    );
  }
}
