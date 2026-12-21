import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/color_extensions.dart';
import '../../../../core/utils/app_size.dart';
import '../../../../widgets/main_widget/app_text.dart';
import '../../../../widgets/main_widget/custom_button.dart';

class SettingsHelper {
  Future<void> openCustomerSupport(BuildContext context) async {
    if (ApiConfig.isGuest == true) {
      await showGuestDialog(context);
      return;
    }
    await context.router.push(const SupportChatRoute());
  }

  Future<void> showGuestDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        content: ConstrainedBox(
          constraints: BoxConstraints(minHeight: SizeConfig.bodyHeight * .3),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                20.verticalSpace,
                AppText(
                  text: context.localizations.login,
                  fontWeight: FontWeight.bold,
                  textSize: 18,
                  color: context.colorScheme.primary,
                ),
                SizedBox(height: SizeConfig.bodyHeight * .04),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: SizeConfig.screenWidth * .02,
                  ),
                  child: AppText(
                    align: TextAlign.center,
                    maxLines: 5,
                    text: context.localizations.guestLogin,
                    color: context.colorScheme.shadow,
                  ),
                ),
                20.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        textSize: 10,
                        height: SizeConfig.bodyHeight * .06,
                        text: context.localizations.login,
                        press: () async {
                          Navigator.pop(context);
                          context.navigateTo(const LoginRoute());
                        },
                      ),
                    ),
                    5.horizontalSpace,
                    Expanded(
                      child: CustomButton(
                        textSize: 10,
                        backgroundColor: Colors.transparent,
                        height: SizeConfig.bodyHeight * .06,
                        textColor: context.colorScheme.primary,
                        text: context.localizations.back,
                        press: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
