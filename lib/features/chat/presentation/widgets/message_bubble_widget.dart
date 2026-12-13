import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/chat/data/models/response/message_model.dart';
import 'package:bond/features/chat/presentation/widgets/ticket_format.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MessageBubbleWidget extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final bool animate;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    required this.isMe,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final bubble = Align(
      alignment: isMe
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: isMe
                ? context.colorScheme.primary
                : context.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(16.r),
              topEnd: Radius.circular(16.r),
              bottomStart: Radius.circular(isMe ? 16.r : 4.r),
              bottomEnd: Radius.circular(isMe ? 4.r : 16.r),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isMe) ...[
                AppText(
                  text: context.localizations.supportTeam,
                  textSize: 11,
                  fontWeight: FontWeight.w600,
                  color: context.colorScheme.primary,
                ),
                SizedBox(height: 4.h),
              ],
              AppText(
                text: message.message ?? '',
                textSize: 13,
                color: isMe ? Colors.white : context.colorScheme.onSurface,
                maxLines: 100,
                textHeight: 1.4,
              ),
              SizedBox(height: 6.h),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppText(
                  text: formatTicketClock(
                    parseTicketTime(message.createdAt),
                    ticketLocale(context),
                  ),
                  textSize: 10,
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.75)
                      : context.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!animate) return bubble;
    return _Appear(child: bubble);
  }
}

class _Appear extends StatefulWidget {
  const _Appear({required this.child});

  final Widget child;

  @override
  State<_Appear> createState() => _AppearState();
}

class _AppearState extends State<_Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut)),
        child: widget.child,
      ),
    );
  }
}
