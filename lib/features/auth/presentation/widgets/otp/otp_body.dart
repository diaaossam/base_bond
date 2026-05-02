import 'package:bond/gen/assets.gen.dart';
import 'package:bond/widgets/image_picker/app_image.dart';
import 'package:flutter/material.dart';
import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../core/utils/app_size.dart';
import 'otp_form.dart';

class OtpBodyWidget extends StatelessWidget {
  final String phone;
  final bool isLogin;

  const OtpBodyWidget({super.key, required this.phone, required this.isLogin});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          color: context.colorScheme.primary,
          height: SizeConfig.bodyHeight * .5,
        ),
        OtpFormWidget(phone: phone,isLogin: isLogin,),
        Positioned(
          left: 0,
          right: 0,
          top: SizeConfig.bodyHeight * 0.15,
          child: AppImage.asset(
            Assets.images.logoWhite.path,
            height: SizeConfig.bodyHeight * .15,
          ),
        ),
      ],
    );
  }
}
