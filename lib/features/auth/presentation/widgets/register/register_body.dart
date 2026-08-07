import 'package:animate_do/animate_do.dart';
import 'package:bond/config/theme/color_scheme.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/widgets/design/auth_hero_background.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'register_form.dart';

class RegisterBodyWidget extends StatelessWidget {
  const RegisterBodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final onHero = AppColorScheme.light.onPrimary;

    return Stack(
      children: [
        AuthHeroBackground(
          heightFactor: 0.38,
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: FadeInDown(
                duration: const Duration(milliseconds: 500),
                child: Padding(
                  padding: EdgeInsets.only(top: SizeConfig.bodyHeight * 0.04),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        text: context.localizations.loginTitle,
                        fontWeight: FontWeight.w700,
                        color: onHero,
                        textSize: 22,
                      ),
                      SizedBox(height: 6.h),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40.w),
                        child: AppText(
                          text: context.localizations.loginBody,
                          color: onHero.withValues(alpha: 0.85),
                          textSize: 13,
                          fontWeight: FontWeight.w400,
                          align: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const RegisterForm(),
      ],
    );
  }
}
