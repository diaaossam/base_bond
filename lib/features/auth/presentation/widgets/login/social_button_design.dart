import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/widgets/design/or_divider.dart';
import 'package:bond/widgets/design/pressable_scale.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../../../core/bloc/helper/base_state.dart';
import '../../../../../core/enum/social_enum.dart';
import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../gen/assets.gen.dart';
import '../../../../../widgets/image_picker/app_image.dart';
import '../../cubit/social_login/social_login_bloc.dart';

class SocialButtonDesign extends StatelessWidget {
  const SocialButtonDesign({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SocialLoginBloc, BaseState>(
      listener: (context, state) {
        if (state.isSuccess) {
          context.router.pushAndPopUntil(
            MainLayoutRoute(),
            predicate: (route) => false,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<SocialLoginBloc>();
        return Column(
          children: [
            OrDivider(text: context.localizations.or),
            SizedBox(height: 20.h),
            socialButton(
              socialEnum: SocialEnum.google,
              bloc: bloc,
              context: context,
              isLoading: state.isLoading,
            ),
            if (Platform.isIOS) ...[
              SizedBox(height: 14.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: SignInWithAppleButton(
                  onPressed: () async {
                    bloc.loginWithSocial(socialEnum: SocialEnum.apple);
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget socialButton({
    required SocialEnum socialEnum,
    required SocialLoginBloc bloc,
    required BuildContext context,
    required bool isLoading,
  }) {
    final scheme = context.colorScheme;

    return PressableScale(
      onTap: isLoading
          ? null
          : () async => bloc.loginWithSocial(socialEnum: socialEnum),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          border: Border.all(color: scheme.outline),
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppImage.asset(
              socialEnum == SocialEnum.google
                  ? Assets.icons.google
                  : Assets.icons.apple,
              size: 22.r,
            ),
            SizedBox(width: 12.w),
            AppText(
              text: socialEnum == SocialEnum.google
                  ? context.localizations.loginViaGoogle
                  : context.localizations.loginViaApple,
              textSize: 14,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}
