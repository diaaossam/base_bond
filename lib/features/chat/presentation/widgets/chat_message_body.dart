import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:bond/features/chat/data/models/response/message_model.dart';
import 'package:bond/features/chat/presentation/cubit/message/message_cubit.dart';
import 'package:bond/features/chat/presentation/cubit/message/ticket_conversation.dart';
import 'package:bond/features/chat/presentation/widgets/ticket_format.dart';
import 'package:bond/widgets/main_widget/app_text.dart';
import 'package:bond/widgets/main_widget/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'chat_messages_shimmer.dart';
import 'empty_message_design.dart';
import 'message_bubble_widget.dart';

class ChatMessagesBody extends StatefulWidget {
  const ChatMessagesBody({super.key});

  @override
  State<ChatMessagesBody> createState() => ChatMessagesBodyState();
}

class ChatMessagesBodyState extends State<ChatMessagesBody>
    with WidgetsBindingObserver {
  final ScrollController _controller = ScrollController();
  final Set<int> _seen = {};
  final Set<int> _animate = {};
  bool _nearBottom = true;
  bool _anchored = false;
  bool _holding = false;
  bool _restoring = false;
  int _unseen = 0;
  int _sendToken = 0;
  double _anchorPixels = 0;
  double _anchorMax = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<MessageCubit>();
    if (state == AppLifecycleState.resumed) {
      cubit.onForeground();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      cubit.onBackground();
    }
  }

  void _onScroll() {
    if (!_controller.hasClients || _restoring) return;
    final position = _controller.position;
    final nearBottom = position.maxScrollExtent - position.pixels < 120;
    if (nearBottom != _nearBottom || (nearBottom && _unseen != 0)) {
      setState(() {
        _nearBottom = nearBottom;
        if (nearBottom) _unseen = 0;
      });
    }
    final conversation = context.read<MessageCubit>().state.data;
    if (position.pixels < 72 &&
        conversation?.hasOlder == true &&
        conversation?.loadingOlder != true) {
      context.read<MessageCubit>().loadOlder();
    }
  }

  void _onConversation(TicketConversation? conversation) {
    if (conversation == null) return;
    if (conversation.loadingOlder && !_holding && _controller.hasClients) {
      _holding = true;
      _anchorPixels = _controller.position.pixels;
      _anchorMax = _controller.position.maxScrollExtent;
    } else if (!conversation.loadingOlder && _holding) {
      _holding = false;
      _restoreScroll();
    }

    final ids = conversation.messages
        .map((message) => message.id?.toInt())
        .whereType<int>()
        .toSet();
    final fresh = ids.difference(_seen);
    final sent = conversation.ownSendToken != _sendToken;
    if (_seen.isNotEmpty && fresh.isNotEmpty) {
      if (_nearBottom || sent) {
        _unseen = 0;
        _scrollToEnd();
      } else {
        _unseen += fresh.length;
      }
      _animate.addAll(fresh);
    }
    if (!_anchored && conversation.messages.isNotEmpty) {
      _anchored = true;
      _scrollToEnd(jump: true);
    }
    _seen
      ..clear()
      ..addAll(ids);
    _sendToken = conversation.ownSendToken;
  }

  void _scrollToEnd({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final target = _controller.position.maxScrollExtent;
      if (jump) {
        _controller.jumpTo(target);
      } else {
        _controller.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _restoreScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final delta = _controller.position.maxScrollExtent - _anchorMax;
      _restoring = true;
      _controller.jumpTo((_anchorPixels + delta).clamp(
        0,
        _controller.position.maxScrollExtent,
      ));
      _restoring = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MessageCubit, BaseState<TicketConversation>>(
      listenWhen: (previous, current) => previous.data != current.data,
      listener: (context, state) => _onConversation(state.data),
      builder: (context, state) {
        final conversation = state.data;
        if (conversation == null && (state.isLoading || state.isInitial)) {
          return const ChatMessagesShimmer();
        }
        if (conversation == null && state.isFailure) {
          return _MessagesRetry(
            onRetry: () => context.read<MessageCubit>().retry(),
          );
        }

        final messages = conversation?.messages ?? const <MessageModel>[];
        if (messages.isEmpty) return const EmptyMessageDesign();

        final rows = _rows(context, messages);
        return Stack(
          children: [
            ListView.builder(
              controller: _controller,
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
              itemCount: rows.length + (conversation?.hasOlder == true ? 1 : 0),
              itemBuilder: (context, index) {
                if (conversation?.hasOlder == true && index == 0) {
                  return _OlderMessages(
                    loading: conversation?.loadingOlder == true,
                    onPressed: () => context.read<MessageCubit>().loadOlder(),
                  );
                }
                final row = rows[conversation?.hasOlder == true ? index - 1 : index];
                if (row.day != null) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: Center(
                      child: AppText.hint(
                        text: formatTicketDay(
                          row.day!,
                          ticketLocale(context),
                          context.localizations,
                        ),
                        textSize: 11,
                      ),
                    ),
                  );
                }
                final message = row.message!;
                final id = message.id?.toInt();
                return Padding(
                  padding: EdgeInsets.only(bottom: 10.h),
                  child: MessageBubbleWidget(
                    message: message,
                    isMe: message.isAdmin != true,
                    animate: id != null && _animate.remove(id),
                  ),
                );
              },
            ),
            if (_unseen > 0)
              PositionedDirectional(
                end: 16.w,
                bottom: 12.h,
                child: _NewMessagesButton(
                  count: _unseen,
                  onPressed: () {
                    setState(() => _unseen = 0);
                    _nearBottom = true;
                    _scrollToEnd();
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  List<_ChatRow> _rows(BuildContext context, List<MessageModel> messages) {
    final rows = <_ChatRow>[];
    DateTime? previousDay;
    for (final message in messages) {
      final time = parseTicketTime(message.createdAt);
      final day = time == null
          ? null
          : DateTime(time.year, time.month, time.day);
      if (day != null && day != previousDay) {
        rows.add(_ChatRow.day(day));
        previousDay = day;
      }
      rows.add(_ChatRow.message(message));
    }
    return rows;
  }
}

class _ChatRow {
  const _ChatRow.day(this.day) : message = null;
  const _ChatRow.message(this.message) : day = null;

  final DateTime? day;
  final MessageModel? message;
}

class _OlderMessages extends StatelessWidget {
  const _OlderMessages({required this.loading, required this.onPressed});

  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Center(
        child: TextButton(
          onPressed: loading ? null : onPressed,
          child: loading
              ? SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.colorScheme.primary,
                  ),
                )
              : AppText(
                  text: context.localizations.loadOlderMessages,
                  textSize: 12,
                  color: context.colorScheme.primary,
                ),
        ),
      ),
    );
  }
}

class _NewMessagesButton extends StatelessWidget {
  const _NewMessagesButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colorScheme.primary,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: AppText(
            text: context.localizations.newTicketMessages(count),
            textSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _MessagesRetry extends StatelessWidget {
  const _MessagesRetry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              text: context.localizations.messagesLoadFailed,
              textSize: 14,
              align: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            CustomButton(
              text: context.localizations.tryAgain,
              press: onRetry,
              width: 160.w,
            ),
          ],
        ),
      ),
    );
  }
}
