import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../../core/extensions/app_localizations_extension.dart';
import '../../../../../core/extensions/color_extensions.dart';
import '../../../../../widgets/main_widget/app_text.dart';

class OtpTimerDesign extends StatefulWidget {
  final Future<bool> Function() onResend;
  final bool isLoading;

  const OtpTimerDesign({
    super.key,
    required this.onResend,
    this.isLoading = false,
  });

  @override
  State<OtpTimerDesign> createState() => _OtpTimerDesignState();
}

class _OtpTimerDesignState extends State<OtpTimerDesign> {
  Timer? _timer;
  late int _countdown;

  @override
  void initState() {
    super.initState();
    _countdown = 60;
    startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppText(
          text: context.localizations.dontReceiveCode,
          color: context.colorScheme.shadow,
          fontWeight: FontWeight.w500,
        ),
        const SizedBox(width: 5),
        TextButton(
          onPressed: _countdown == 0 && !widget.isLoading ? _resendOtp : null,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: AppText(
            text: context.localizations.resendCode,
            color: _countdown == 0 && !widget.isLoading
                ? context.colorScheme.tertiary
                : context.colorScheme.shadow,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (_countdown > 0) ...[
          const SizedBox(width: 5),
          AppText(
            text: "($_countdown)",
            color: context.colorScheme.shadow,
            fontWeight: FontWeight.w600,
          ),
        ],
      ],
    );
  }

  void startTimer() {
    const oneSecond = Duration(seconds: 1);
    _timer = Timer.periodic(oneSecond, (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_countdown <= 1) {
          _countdown = 0;
          timer.cancel();
        } else {
          _countdown--;
        }
      });
    });
  }

  Future<void> _resendOtp() async {
    if (_countdown != 0 || widget.isLoading) {
      return;
    }

    final wasSent = await widget.onResend();
    if (!mounted || !wasSent) {
      return;
    }

    setState(() => _countdown = 60);
    startTimer();
  }
}
