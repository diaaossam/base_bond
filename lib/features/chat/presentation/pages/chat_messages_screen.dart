import 'package:auto_route/annotations.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/core/services/socket.dart';
import 'package:bond/features/chat/data/models/response/ticket_model.dart';
import 'package:bond/features/chat/presentation/cubit/message/ticket_conversation.dart';
import 'package:bond/features/chat/presentation/widgets/ticket_format.dart';
import 'package:bond/widgets/app_bar/custom_app_bar.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../config/dependencies/injectable_dependencies.dart';
import '../cubit/message/message_cubit.dart';
import '../widgets/chat_message_body.dart';
import '../widgets/chat_input_widget.dart';

@RoutePage()
class ChatMessagesScreen extends StatelessWidget {
  final TicketModel ticketModel;

  const ChatMessagesScreen({super.key, required this.ticketModel});

  @override
  Widget build(BuildContext context) {
    final ticketId = ticketModel.id?.toInt() ?? 0;
    return BlocProvider(
      create: (context) => sl<MessageCubit>()
        ..open(
          ticketId: ticketId,
          status: ticketModel.status,
          ticketNumber: ticketModel.ticketNumber,
        ),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: CustomAppBar(
          title: ticketModel.title?.trim().isNotEmpty == true
              ? ticketModel.title!
              : context.localizations.customerSupport,
          showBackButton: true,
        ),
        body: Column(
          children: [
            const _TicketChatHeader(),
            const Expanded(child: ChatMessagesBody()),
            ChatInputWidget(ticketId: ticketId),
          ],
        ),
      ),
    );
  }
}

class _TicketChatHeader extends StatelessWidget {
  const _TicketChatHeader();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MessageCubit, BaseState<TicketConversation>>(
      builder: (context, state) {
        final conversation = state.data;
        final status = conversation?.status;
        final number = conversation?.ticketNumber;
        final statusColor = ticketStatusColor(status, context.colorScheme.primary);
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          color: context.colorScheme.surface,
          child: Row(
            children: [
              if (number != null && number.isNotEmpty)
                Expanded(
                  child: AppText(
                    text: '#$number',
                    textSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.colorScheme.primary,
                  ),
                )
              else
                const Spacer(),
              if (status != null && status.isNotEmpty) ...[
                _StatusPill(
                  label: ticketStatusLabel(context.localizations, status),
                  color: statusColor,
                ),
                SizedBox(width: 8.w),
              ],
              _ConnectionLabel(state: conversation?.connection),
            ],
          ),
        );
      },
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: AppText(
        text: label,
        textSize: 10,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ConnectionLabel extends StatelessWidget {
  const _ConnectionLabel({required this.state});

  final SocketConnectionState? state;

  @override
  Widget build(BuildContext context) {
    final localization = context.localizations;
    final live = state == SocketConnectionState.connected;
    final connecting =
        state == SocketConnectionState.connecting ||
        state == SocketConnectionState.reconnecting;
    final label = live
        ? localization.realtimeLive
        : connecting
        ? localization.realtimeConnecting
        : localization.realtimeDelayed;
    final color = live
        ? const Color(0xFF22C55E)
        : context.colorScheme.onSurface.withValues(alpha: 0.55);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6.w,
          height: 6.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 4.w),
        AppText(text: label, textSize: 10, color: color),
      ],
    );
  }
}
