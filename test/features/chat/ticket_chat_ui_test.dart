import 'package:bond/core/services/realtime/realtime_session.dart';
import 'package:bond/core/services/socket.dart';
import 'package:bond/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:bond/features/chat/data/models/response/message_model.dart';
import 'package:bond/features/chat/data/models/response/ticket_messages_page.dart';
import 'package:bond/features/chat/data/models/response/ticket_model.dart';
import 'package:bond/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:bond/features/chat/presentation/cubit/message/message_cubit.dart';
import 'package:bond/features/chat/presentation/widgets/chat_input_widget.dart';
import 'package:bond/features/chat/presentation/widgets/message_bubble_widget.dart';
import 'package:bond/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('customer and support bubbles follow English and Arabic direction', (
    tester,
  ) async {
    await _pumpBubble(
      tester,
      locale: 'en',
      isMe: true,
      text: 'Customer message',
    );
    expect(_bubble(tester).right, greaterThan(_width(tester) - 8));

    await _pumpBubble(
      tester,
      locale: 'en',
      isMe: false,
      text: 'Support message',
    );
    expect(find.text('Support Team'), findsOneWidget);
    expect(_bubble(tester).left, lessThan(8));

    await _pumpBubble(
      tester,
      locale: 'ar',
      isMe: true,
      text: 'رسالة العميل',
    );
    expect(
      Directionality.of(tester.element(find.text('رسالة العميل'))),
      TextDirection.rtl,
    );
    expect(_bubble(tester).left, lessThan(8));

    await _pumpBubble(
      tester,
      locale: 'ar',
      isMe: false,
      text: 'رسالة الدعم',
    );
    expect(find.text('فريق الدعم'), findsOneWidget);
    expect(_bubble(tester).right, greaterThan(_width(tester) - 8));
  });

  testWidgets('a closed ticket disables the composer in both languages', (
    tester,
  ) async {
    await _pumpComposer(tester, locale: 'en');
    expect(find.text('This ticket is closed'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await _pumpComposer(tester, locale: 'ar');
    expect(find.text('هذه التذكرة مغلقة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('هذه التذكرة مغلقة'))),
      TextDirection.rtl,
    );
  });
}

Rect _bubble(WidgetTester tester) {
  return tester.getRect(find.byType(Container).first);
}

double _width(WidgetTester tester) => tester.getSize(find.byType(Scaffold)).width;

Future<void> _pumpBubble(
  WidgetTester tester, {
  required String locale,
  required bool isMe,
  required String text,
}) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(400, 800),
      builder: (context, _) => MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Scaffold(
          body: MessageBubbleWidget(
            message: MessageModel(id: 1, message: text, isAdmin: !isMe),
            isMe: isMe,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpComposer(WidgetTester tester, {required String locale}) async {
  final source = _ClosedChat();
  final socket = SocketService(_DisabledRealtime());
  final repository = ChatRepositoryImpl(chatRemoteDataSource: source);
  final cubit = MessageCubit(repository, socket, _IdleSession(socket));
  addTearDown(cubit.close);
  addTearDown(socket.dispose);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(400, 800),
      builder: (context, _) => MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: const ChatInputWidget(ticketId: 4),
          ),
        ),
      ),
    ),
  );
  await cubit.open(ticketId: 4, status: 'closed');
  await tester.pumpAndSettle();
}

class _DisabledRealtime implements RealtimeTokenProvider {
  @override
  Future<RealtimeConfig> fetchConfig() async =>
      const RealtimeConfig(enabled: false);
}

class _IdleSession extends RealtimeSession {
  _IdleSession(super.socket);
}

class _ClosedChat implements ChatRemoteDataSource {
  @override
  Future<TicketModel> createTicket({
    required String title,
    required String message,
  }) async => TicketModel(id: 4);

  @override
  Future<List<TicketModel>> getAllTickets() async => const [];

  @override
  Future<TicketMessagesPage> getMessages({
    required int ticketId,
    int? afterId,
    int? beforeId,
    int limit = 50,
  }) async {
    return const TicketMessagesPage(
      messages: [],
      ticketStatus: 'closed',
      hasMore: false,
    );
  }

  @override
  Future<MessageModel> sendMessage({
    required int ticketId,
    required String message,
  }) async => MessageModel(id: 1, message: message);
}
