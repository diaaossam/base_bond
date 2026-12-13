import 'package:bond/config/theme/theme_helper.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/chat/presentation/cubit/message/message_cubit.dart';
import 'package:bond/features/chat/presentation/cubit/message/ticket_conversation.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/main_widget/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatInputWidget extends StatefulWidget {
  final int ticketId;

  const ChatInputWidget({super.key, required this.ticketId});

  @override
  State<ChatInputWidget> createState() => _ChatInputWidgetState();
}

class _ChatInputWidgetState extends State<ChatInputWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MessageCubit, BaseState<TicketConversation>>(
      builder: (context, state) {
        final closed = state.data?.isClosed == true;
        final sending = state.isLoading && state.identifier == 'sendMessage';
        if (closed) {
          return Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: AppText(
                text: context.localizations.ticketClosedReply,
                textSize: 12,
                align: TextAlign.center,
                color: context.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          );
        }

        final canSend = _hasText && !sending;
        return Padding(
          padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 12.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: CustomTextFormField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: 4,
                  minLines: 1,
                  textInputAction: TextInputAction.newline,
                  onChanged: (value) =>
                      setState(() => _hasText = value?.trim().isNotEmpty == true),
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: context.localizations.typeMessage,
                    focusedBorder: ThemeHelper().buildMainTffBorder(context: context),
                    enabledBorder: ThemeHelper().buildMainTffBorder(context: context),
                    border: ThemeHelper().buildMainTffBorder(context: context),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 12.w,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: canSend ? () => _send(context) : null,
                child: Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: canSend
                        ? context.colorScheme.primary
                        : context.colorScheme.shadow.withValues(alpha: 0.35),
                  ),
                  child: Center(
                    child: sending
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Transform.flip(
                            flipX: Directionality.of(context) == TextDirection.rtl,
                            child: Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _send(BuildContext context) async {
    final message = _controller.text.trim();
    if (message.isEmpty) return;
    final sent = await context.read<MessageCubit>().sendMessage(
      ticketId: widget.ticketId,
      message: message,
    );
    if (!sent || !mounted) return;
    _controller.clear();
    setState(() => _hasText = false);
    _focusNode.requestFocus();
  }
}
