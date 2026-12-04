import 'package:animate_do/animate_do.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/config/theme/theme_helper.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/utils/app_constant.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/auth/data/models/request/login_params.dart';
import 'package:bond/features/auth/presentation/cubit/login_cubit/login_cubit.dart';
import 'package:bond/features/auth/presentation/widgets/login/phone_text_form_field.dart';
import 'package:bond/features/auth/presentation/widgets/login/social_button_design.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/extensions/validitor_extention.dart';
import 'dont_have_account.dart';

class LoginForm extends StatelessWidget {
  LoginForm({super.key});

  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  final isPasswordVisible = ValueNotifier(false);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Align(
      child: FadeInUp(
        duration: const Duration(milliseconds: 550),
        child: Container(
          margin: EdgeInsets.only(top: SizeConfig.bodyHeight * 0.28),
          width: double.infinity,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.12),
                blurRadius: 32,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: FormBuilder(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24.w,
                28.h,
                24.w,
                MediaQuery.viewInsetsOf(context).bottom + 28.h,
              ),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeIn(
                    delay: const Duration(milliseconds: 120),
                    child: Column(
                      children: [
                        AppText(
                          text: context.localizations.loginTitle,
                          fontWeight: FontWeight.w700,
                          textSize: 20,
                          color: scheme.onSurface,
                        ),
                        SizedBox(height: 8.h),
                        AppText(
                          text: context.localizations.loginBody,
                          textSize: 12,
                          fontWeight: FontWeight.w400,
                          color: scheme.onSurfaceVariant,
                          align: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 28.h),
                  FadeInUp(
                    delay: const Duration(milliseconds: 180),
                    child: MobileNumberField(
                      title: context.localizations.phoneNumber,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  FadeInUp(
                    delay: const Duration(milliseconds: 240),
                    child: BlocConsumer<LoginCubit, BaseState>(
                      listener: (context, state) {
                        if (state.isSuccess) {
                          AppConstant.showCustomSnakeBar(
                            context,
                            state.data,
                            true,
                          );
                          context.router.push(
                            OtpRoute(
                              phone: _formKey.fieldValue("phone"),
                              isLogin: true,
                            ),
                          );
                        }
                      },
                      builder: (context, state) {
                        return CustomButton(
                          text: context.localizations.login,
                          isLoading: state.isLoading,
                          radius: ThemeHelper.buttonRadius,
                          press: () {
                            if (!_formKey.currentState!.saveAndValidate()) {
                              return;
                            }
                            context.read<LoginCubit>().sendOtp(
                              loginParams: LoginParams(
                                phone: _formKey.fieldValue("phone"),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 12.h),
                  FadeInUp(
                    delay: const Duration(milliseconds: 280),
                    child: CustomButton.outline(
                      text: context.localizations.loginAsGuest,
                      radius: ThemeHelper.buttonRadius,
                      press: () => context.router.pushAndPopUntil(
                        MainLayoutRoute(),
                        predicate: (route) => false,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  FadeIn(
                    delay: const Duration(milliseconds: 320),
                    child: const DontHaveAccountWidget(),
                  ),
                  SizedBox(height: 24.h),
             /*     FadeInUp(
                    delay: const Duration(milliseconds: 360),
                    child: const SocialButtonDesign(),
                  ),*/
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
