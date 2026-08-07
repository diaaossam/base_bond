import 'dart:io';

import 'package:animate_do/animate_do.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/config/theme/theme_helper.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/extensions/validitor_extention.dart';
import 'package:bond/core/utils/app_constant.dart';
import 'package:bond/core/utils/app_size.dart';
import 'package:bond/features/auth/data/models/request/register_params.dart';
import 'package:bond/features/auth/presentation/cubit/register_cubit/register_cubit.dart';
import 'package:bond/features/auth/presentation/widgets/login/phone_text_form_field.dart';
import 'package:bond/features/auth/presentation/widgets/register/already_have_account.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:bond/widgets/main_widget/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import '../../../../../gen/assets.gen.dart';
import '../../../../../widgets/image_picker/app_image.dart';
import '../../../../../widgets/image_picker/media_form_field.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Align(
      child: FadeInUp(
        duration: const Duration(milliseconds: 550),
        child: Container(
          margin: EdgeInsets.only(top: SizeConfig.bodyHeight * 0.2),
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
                24.h,
                24.w,
                MediaQuery.viewInsetsOf(context).bottom + 28.h,
              ),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeIn(
                    child: Center(
                      child: MediaFormField(
                        onDataReceived: (File file) {},
                        height: SizeConfig.bodyHeight * 0.11,
                        width: SizeConfig.bodyHeight * 0.11,
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  FadeInUp(
                    delay: const Duration(milliseconds: 100),
                    child: CustomTextFormField(
                      name: "username",
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      hintText: context.localizations.fullName,
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.w),
                        child: AppImage.asset(
                          Assets.icons.user,
                          size: 18.r,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      validator: FormBuilderValidators.required(
                        errorText: context.localizations.validation,
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  FadeInUp(
                    delay: const Duration(milliseconds: 150),
                    child: const MobileNumberField(isRequired: true),
                  ),
                  SizedBox(height: 14.h),
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: CustomTextFormField(
                      name: "email",
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      hintText:
                          "${context.localizations.email} ${context.localizations.optional}",
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(12.w),
                        child: AppImage.asset(
                          Assets.icons.email,
                          size: 18.r,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 28.h),
                  FadeInUp(
                    delay: const Duration(milliseconds: 250),
                    child: BlocConsumer<RegisterCubit, BaseState>(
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
                              isLogin: false,
                            ),
                          );
                        }
                      },
                      builder: (context, state) {
                        return CustomButton(
                          text: context.localizations.register,
                          isLoading: state.isLoading,
                          radius: ThemeHelper.buttonRadius,
                          press: () {
                            if (!_formKey.currentState!.saveAndValidate()) {
                              return;
                            }
                            final fields = _formKey.currentState!.fields;
                            final params = RegisterParams(
                              name: fields['username']?.value as String?,
                              phone: fields['phone']?.value as String?,
                              image: (fields['media']?.value as File?)?.path,
                              email: fields['email']?.value as String?,
                            );

                            context
                                .read<RegisterCubit>()
                                .register(params: params);
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 20.h),
                  FadeIn(
                    delay: const Duration(milliseconds: 300),
                    child: const AlreadyHaveAccountWidget(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
