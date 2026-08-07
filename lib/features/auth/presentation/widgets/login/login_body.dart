import 'package:animate_do/animate_do.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/design/auth_hero_background.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'login_form.dart';

class LoginBodyWidget extends StatelessWidget {
  const LoginBodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const AuthHeroBackground(heightFactor: 0.4),
        SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: FadeInDown(
              duration: const Duration(milliseconds: 500),
              child: Padding(
                padding: EdgeInsets.only(top: 12.h),
                child: AppImage.asset(
                  Assets.images.logoWhite.path,
                  height: SizeConfig.bodyHeight * 0.2,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        LoginForm(),
      ],
    );
  }
}
