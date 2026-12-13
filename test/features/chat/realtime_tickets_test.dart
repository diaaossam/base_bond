import 'dart:async';

import 'package:bond/core/services/notification_service/ticket_notifications.dart';
import 'package:bond/core/services/realtime/realtime_ids.dart';
import 'package:bond/core/services/realtime/realtime_session.dart';
import 'package:bond/core/services/socket.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:bond/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:bond/features/chat/data/models/response/message_model.dart';
import 'package:bond/features/chat/data/models/response/ticket_messages_page.dart';
import 'package:bond/features/chat/data/models/response/ticket_model.dart';
import 'package:bond/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:bond/features/chat/data/ticket_message_query.dart';
import 'package:bond/features/chat/presentation/cubit/message/message_cubit.dart';
import 'package:bond/features/chat/presentation/cubit/tickets/ticket_cubit.dart';
import 'package:bond/features/chat/presentation/cubit/message/ticket_polling.dart';
import 'package:bond/features/chat/presentation/cubit/message/ticket_thread.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SocketService.retrySchedule = SocketService.defaultRetryDelays;
    TicketNotifications.debugReset();
  });

  tearDown(() {
    SocketService.retrySchedule = SocketService.defaultRetryDelays;
    TicketNotifications.debugReset();
  });

  group('authentication lifecycle', () {
    test('starts after a restored session and stops on logout', () async {
      final provider = _ConfigProvider(const RealtimeConfig(enabled: false));
      final socket = SocketService(provider);
      final session = RealtimeSession(socket);
      addTearDown(session.dispose);

      ApiConfig.userToken = 'account-a';
      ApiConfig.isGuest = false;
      session.attach();
      await _wait();

      expect(provider.calls, 1);
      expect(socket.sessionId, isNotNull);
      expect(socket.state, SocketConnectionState.disabled);

      ApiConfig.userToken = null;
      ApiConfig.isGuest = true;
      ApiConfig.changes.value++;
      await _wait();

      expect(socket.sessionId, isNull);
      expect(socket.state, SocketConnectionState.disconnected);
    });

    test('account switching replaces the socket session', () async {
      final provider = _ConfigProvider(const RealtimeConfig(enabled: false));
      final socket = SocketService(provider);
      final session = RealtimeSession(socket);
      addTearDown(session.dispose);

      ApiConfig.userToken = 'account-a';
      ApiConfig.isGuest = false;
      session.attach();
      await _wait();
      final first = socket.sessionId;

      ApiConfig.userToken = 'account-b';
      ApiConfig.changes.value++;
      await _wait();

      expect(socket.sessionId, isNot(first));
      expect(provider.calls, 2);
      expect(socket.state, SocketConnectionState.disabled);
    });

    test('logout during token fetching does not connect', () async {
      final gate = _ConfigProvider.gated();
      final socket = SocketService(gate.provider);
      final session = RealtimeSession(socket);
      addTearDown(session.dispose);

      ApiConfig.userToken = 'account-a';
      ApiConfig.isGuest = false;
      session.attach();
      await Future<void>.delayed(Duration.zero);

      ApiConfig.userToken = null;
      ApiConfig.isGuest = true;
      ApiConfig.changes.value++;
      gate.completer.complete(_usableConfig());
      await _wait();

      expect(socket.sessionId, isNull);
      expect(socket.isConnected, isFalse);
      expect(socket.state, SocketConnectionState.disconnected);
    });

    test('the same authenticated session does not open twice', () async {
      final gate = _ConfigProvider.gated();
      final socket = SocketService(gate.provider);
      addTearDown(socket.dispose);

      final first = socket.start(sessionId: 'session-a');
      await Future<void>.delayed(Duration.zero);
      await socket.start(sessionId: 'session-a');
      expect(gate.provider.calls, 1);

      gate.completer.complete(const RealtimeConfig(enabled: false));
      await first;
      expect(socket.state, SocketConnectionState.disabled);
    });
  });

  group('realtime availability', () {
    test('disabled realtime does not connect', () async {
      final socket = SocketService(
        _ConfigProvider(const RealtimeConfig(enabled: false)),
      );
      addTearDown(socket.dispose);
      await socket.start(sessionId: 'session-a');
      expect(socket.state, SocketConnectionState.disabled);
      expect(socket.isConnected, isFalse);
    });

    test('an unauthorized token response stops the session', () async {
      final socket = SocketService(
        _ThrowingProvider(const RealtimeUnauthorized()),
      );
      addTearDown(socket.dispose);
      await socket.start(sessionId: 'session-a');
      expect(socket.sessionId, isNull);
      expect(socket.state, SocketConnectionState.disconnected);
    });

    test('an expired token is rejected and a later config is used', () async {
      SocketService.retrySchedule = const [Duration.zero];
      final provider = _QueueProvider([
        _usableConfig(expiresIn: const Duration(seconds: 5)),
        const RealtimeConfig(enabled: false),
      ]);
      final socket = SocketService(provider);
      addTearDown(socket.dispose);

      await socket.start(sessionId: 'session-a');
      await _wait();

      expect(
        _usableConfig(expiresIn: const Duration(seconds: 5)).isUsable,
        isFalse,
      );
      expect(provider.calls, 2);
      expect(socket.state, SocketConnectionState.disabled);
      expect(socket.isConnected, isFalse);
    });

    test('resume asks for a new config after realtime was disabled', () async {
      final provider = _ConfigProvider(const RealtimeConfig(enabled: false));
      final socket = SocketService(provider);
      addTearDown(socket.dispose);
      await socket.start(sessionId: 'session-a');
      await socket.reconnect();
      expect(provider.calls, 2);
      expect(socket.state, SocketConnectionState.disabled);
    });

    test(
      'auth failures are recognized without treating every error as 401',
      () {
        expect(socketErrorIsUnauthorized({'code': '401'}), isTrue);
        expect(socketErrorIsUnauthorized('token expired'), isTrue);
        expect(socketErrorIsUnauthorized('unauthorized'), isTrue);
        expect(socketErrorIsUnauthorized('timeout'), isFalse);
      },
    );
  });

  group('messages', () {
    test('parses meta, string ids, and refuses both cursors', () {
      final page = TicketMessagesPage.fromResponse({
        'data': [
          {
            'id': '5',
            'message': 'مرحبا',
            'user': {'id': '6', 'name': 'Customer'},
            'admin': null,
            'is_admin': false,
            'created_at': '2026-12-03 20:43:14',
          },
        ],
        'meta': {
          'ticket_id': '15',
          'ticket_status': 'pending',
          'has_more': true,
          'oldest_id': '5',
          'latest_id': '5',
        },
      });

      expect(page.ticketId, 15);
      expect(page.ticketStatus, 'pending');
      expect(page.hasMore, isTrue);
      expect(page.oldestId, 5);
      expect(page.latestId, 5);
      expect(page.messages.single.isAdmin, isFalse);
      expect(ticketMessageQuery(afterId: 4), {'limit': 50, 'after_id': 4});
      expect(ticketMessageQuery(beforeId: 3, limit: 1), {
        'limit': 1,
        'before_id': 3,
      });
      expect(
        () => ticketMessageQuery(afterId: 1, beforeId: 2),
        throwsArgumentError,
      );
    });

    test('merges rest, socket, and sent messages once and keeps order', () {
      final thread = TicketThread(ticketId: 15, status: 'open');
      thread.merge([_message(2), _message(1)]);
      thread.merge([_message(2, text: 'updated')]);
      thread.merge([_message(3)]);
      expect(thread.messages.map((message) => message.id), [1, 2, 3]);
      expect(thread.messages[1].message, 'updated');
    });

    test(
      'a newer socket message does not hide older missed messages',
      () async {
        final thread = TicketThread(ticketId: 15)..advanceCursor(2);
        thread.merge([_message(1), _message(2), _message(5)]);
        expect(thread.restCursor, 2);

        final result = await catchUpTicketMessages(
          thread: thread,
          isCancelled: () => false,
          fetch: (afterId) async {
            expect(afterId, 2);
            return _page([3, 4, 5], latest: 5);
          },
        );

        expect(result, TicketCatchUpResult.done);
        expect(thread.messages.map((message) => message.id), [1, 2, 3, 4, 5]);
        expect(thread.restCursor, 5);
      },
    );

    test(
      'catch-up walks every newer page and stops when the cursor stalls',
      () async {
        final thread = TicketThread(ticketId: 1)..advanceCursor(0);
        final calls = <int>[];
        final result = await catchUpTicketMessages(
          thread: thread,
          isCancelled: () => false,
          fetch: (afterId) async {
            calls.add(afterId);
            if (afterId == 0) return _page([1, 2], latest: 2, hasMore: true);
            if (afterId == 2) return _page([3, 4], latest: 4, hasMore: true);
            return _page(const [], latest: 4, hasMore: true);
          },
        );

        expect(result, TicketCatchUpResult.stalled);
        expect(calls, [0, 2, 4]);
        expect(thread.messages.map((message) => message.id), [1, 2, 3, 4]);
        expect(thread.restCursor, 4);
      },
    );

    test('a cancelled catch-up ignores the late page', () async {
      final thread = TicketThread(ticketId: 1)..advanceCursor(1);
      var cancelled = false;
      final result = await catchUpTicketMessages(
        thread: thread,
        isCancelled: () => cancelled,
        fetch: (afterId) async {
          cancelled = true;
          return _page([2], latest: 2);
        },
      );
      expect(result, TicketCatchUpResult.cancelled);
      expect(thread.messages, isEmpty);
      expect(thread.restCursor, 1);
    });

    test(
      'older pages prepend history and stop when the cursor does not move',
      () {
        final thread = TicketThread(ticketId: 1)
          ..merge([_message(5)])
          ..hasOlder = true;
        thread.applyOlderPage(
          _page([3, 4], oldest: 3, latest: 4, hasMore: true),
          5,
        );
        expect(thread.messages.map((message) => message.id), [3, 4, 5]);
        expect(thread.hasOlder, isTrue);

        thread.applyOlderPage(_page(const [], oldest: 3, latest: 3), 3);
        expect(thread.hasOlder, isFalse);
      },
    );

    test('rest status does not overwrite a newer socket status', () {
      final thread = TicketThread(ticketId: 1, status: 'open');
      final epoch = thread.captureStatusEpoch();
      thread.applySocketStatus('closed');
      thread.applyRestStatus('pending', epoch);
      expect(thread.status, 'closed');
      expect(thread.isClosed, isTrue);

      final later = thread.captureStatusEpoch();
      thread.applyRestStatus('pending', later);
      expect(thread.status, 'pending');
    });

    test('only one catch-up request runs at a time', () async {
      final source = _FakeChat()..pages.add(_page([1], latest: 1));
      final repository = ChatRepositoryImpl(chatRemoteDataSource: source);
      final socket = SocketService(
        _ConfigProvider(const RealtimeConfig(enabled: false)),
      );
      final cubit = MessageCubit(repository, socket, RealtimeSession(socket));
      addTearDown(cubit.close);
      addTearDown(socket.dispose);

      await cubit.open(ticketId: 7);
      source.hold = Completer<void>();
      source.pages.add(_page([2], latest: 2));
      final first = cubit.catchUp();
      final second = cubit.catchUp();
      await Future<void>.delayed(Duration.zero);
      expect(source.maxInFlight, 1);
      source.hold!.complete();
      await Future.wait([first, second]);
      expect(source.maxInFlight, 1);
      expect(cubit.state.data?.messages.map((message) => message.id), [1, 2]);
    });

    test(
      'the first page is the current window and has_more is older history',
      () async {
        final source = _FakeChat()
          ..pages.add(_page([4, 5], oldest: 4, latest: 5, hasMore: true));
        final repository = ChatRepositoryImpl(chatRemoteDataSource: source);
        final socket = SocketService(
          _ConfigProvider(const RealtimeConfig(enabled: false)),
        );
        final cubit = MessageCubit(repository, socket, RealtimeSession(socket));
        addTearDown(cubit.close);
        addTearDown(socket.dispose);

        await cubit.open(ticketId: 7);

        expect(source.afterIds, [null]);
        expect(source.beforeIds, [null]);
        expect(cubit.state.data?.hasOlder, isTrue);
        expect(cubit.state.data?.messages.map((message) => message.id), [4, 5]);
      },
    );

    test('a limited catch-up resumes from the last confirmed cursor', () async {
      MessageCubit.catchUpPageLimit = 2;
      addTearDown(() => MessageCubit.catchUpPageLimit = 20);
      final source = _FakeChat()
        ..pages.addAll([
          _page([1], latest: 1),
          _page([2], latest: 2, hasMore: true),
          _page([3], latest: 3, hasMore: true),
          _page([4], latest: 4),
        ]);
      final repository = ChatRepositoryImpl(chatRemoteDataSource: source);
      final socket = SocketService(
        _ConfigProvider(const RealtimeConfig(enabled: false)),
      );
      final cubit = MessageCubit(repository, socket, RealtimeSession(socket));
      addTearDown(cubit.close);
      addTearDown(socket.dispose);

      await cubit.open(ticketId: 7);
      await cubit.catchUp();

      expect(source.afterIds, [null, 1, 2, 3]);
      expect(cubit.state.data?.messages.map((message) => message.id), [
        1,
        2,
        3,
        4,
      ]);
    });

    test('closing the conversation cancels catch-up and polling', () async {
      final source = _FakeChat()..pages.add(_page([1], latest: 1));
      final repository = ChatRepositoryImpl(chatRemoteDataSource: source);
      final socket = SocketService(
        _ConfigProvider(const RealtimeConfig(enabled: false)),
      );
      final cubit = MessageCubit(repository, socket, RealtimeSession(socket));
      addTearDown(socket.dispose);

      await cubit.open(ticketId: 7);
      await cubit.close();
      await cubit.catchUp();

      expect(source.calls, 1);
    });

    test('a closed ticket is not sent', () async {
      final source = _FakeChat()..pages.add(_page(const [], status: 'closed'));
      final repository = ChatRepositoryImpl(chatRemoteDataSource: source);
      final socket = SocketService(
        _ConfigProvider(const RealtimeConfig(enabled: false)),
      );
      final cubit = MessageCubit(repository, socket, RealtimeSession(socket));
      addTearDown(cubit.close);
      addTearDown(socket.dispose);

      await cubit.open(ticketId: 7, status: 'closed');
      final sent = await cubit.sendMessage(ticketId: 7, message: 'hello');
      expect(sent, isFalse);
      expect(source.sent, 0);
    });
  });

  group('ticket list', () {
    test('a new message moves that ticket to the top', () async {
      final source = _FakeChat()
        ..tickets = [
          TicketModel(id: 2, title: 'Older', status: 'open'),
          TicketModel(id: 1, title: 'Newer', status: 'open'),
        ];
      final cubit = _ticketCubit(source);
      addTearDown(cubit.close);

      await cubit.getAllTickets();
      cubit.watchRealtime();
      cubit.applySocketEvent(
        const SocketEvent(
          type: SocketEventType.ticketMessageCreated,
          data: {'ticket_id': 1, 'ticket_status': 'open'},
          sessionId: 'session',
        ),
      );

      expect(cubit.state.data?.map((ticket) => ticket.id), [1, 2]);
    });

    test('a status change stays in place', () async {
      final source = _FakeChat()
        ..tickets = [
          TicketModel(id: 2, title: 'Older', status: 'open'),
          TicketModel(id: 1, title: 'Newer', status: 'pending'),
        ];
      final cubit = _ticketCubit(source);
      addTearDown(cubit.close);

      await cubit.getAllTickets();
      cubit.watchRealtime();
      cubit.applySocketEvent(
        const SocketEvent(
          type: SocketEventType.ticketStatusChanged,
          data: {'ticket_id': 1, 'ticket_status': 'closed'},
          sessionId: 'session',
        ),
      );

      expect(cubit.state.data?.map((ticket) => ticket.id), [2, 1]);
      expect(cubit.state.data?.last.status, 'closed');
    });

    test('an unknown ticket refreshes the list once', () async {
      final source = _FakeChat()
        ..tickets = [TicketModel(id: 2, title: 'Known', status: 'open')];
      final cubit = _ticketCubit(source);
      addTearDown(cubit.close);

      await cubit.getAllTickets();
      final before = source.refreshes;
      cubit.watchRealtime();
      cubit.applySocketEvent(
        const SocketEvent(
          type: SocketEventType.ticketMessageCreated,
          data: {'ticket_id': 99},
          sessionId: 'session',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(source.refreshes, before + 1);
      expect(cubit.state.data?.map((ticket) => ticket.id), [2]);
    });

    test('closing the list drops later socket events', () async {
      final source = _FakeChat()
        ..tickets = [TicketModel(id: 2, title: 'Known', status: 'open')];
      final cubit = _ticketCubit(source);
      await cubit.getAllTickets();
      cubit.watchRealtime();
      await cubit.close();

      cubit.applySocketEvent(
        const SocketEvent(
          type: SocketEventType.ticketStatusChanged,
          data: {'ticket_id': 2, 'ticket_status': 'closed'},
          sessionId: 'session',
        ),
      );

      expect(cubit.state.data?.single.status, 'open');
    });
  });

  group('polling', () {
    test('uses one timer and skips a tick that is still running', () {
      fakeAsync((async) {
        final polling = TicketPolling(interval: const Duration(seconds: 15));
        var calls = 0;
        final gate = Completer<void>();
        polling.update(
          enabled: true,
          onTick: () {
            calls++;
            return gate.future;
          },
        );
        async.elapse(const Duration(seconds: 15));
        expect(calls, 1);
        async.elapse(const Duration(seconds: 15));
        expect(calls, 1);
        expect(polling.isInFlight, isTrue);
        gate.complete();
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 15));
        expect(calls, 2);

        polling.update(enabled: false, onTick: () async {});
        expect(polling.isActive, isFalse);
        async.elapse(const Duration(seconds: 15));
        expect(calls, 2);
      });
    });
  });

  group('notifications', () {
    test('parses string ids and ignores removed chat redirects', () {
      expect(realtimeId('15'), 15);
      expect(realtimeId(15), 15);
      final push = TicketPush.parse({
        'type': 'ticket_replied',
        'ticket_id': '15',
        'message_id': '301',
        'redirect_type': 'ticket',
        'redirect_id': '15',
      });
      expect(push?.ticketId, 15);
      expect(push?.messageId, 301);
      expect(
        TicketPush.parse({'redirect_type': 'chat', 'redirect_id': '4'}),
        isNull,
      );
      expect(
        TicketPush.parse({'type': 'chat_message', 'ticket_id': '4'}),
        isNull,
      );
    });

    test('suppresses a foreground push only when that message is visible', () {
      TicketPresence.bind(15, [301]);
      expect(
        TicketNotifications.shouldSuppressForeground({
          'type': 'ticket_replied',
          'ticket_id': '15',
          'message_id': '301',
        }),
        isTrue,
      );
      expect(
        TicketNotifications.shouldSuppressForeground({
          'type': 'ticket_replied',
          'ticket_id': '15',
          'message_id': '302',
        }),
        isFalse,
      );
      expect(
        TicketNotifications.shouldSuppressForeground({
          'type': 'ticket_replied',
          'ticket_id': '16',
          'message_id': '301',
        }),
        isFalse,
      );
      expect(
        TicketNotifications.shouldSuppressForeground({
          'type': 'order',
          'order_id': '1',
        }),
        isFalse,
      );
    });

    test('opens a ticket once and keeps a terminated launch until flush', () {
      final opened = <int>[];
      TicketNotifications.debugOpen = opened.add;
      TicketNotifications.remember({
        'redirect_type': 'ticket',
        'redirect_id': '9',
        'message_id': '3',
      });
      TicketNotifications.flush();
      TicketNotifications.openFromData({
        'redirect_type': 'ticket',
        'redirect_id': '9',
      });
      expect(opened, [9]);
    });
  });

  test('session ids are unique', () {
    final ids = List.generate(20, (_) => newRealtimeSessionId());
    expect(ids.toSet(), hasLength(20));
    expect(ids.every((id) => id.length == 32), isTrue);
  });
}

Future<void> _wait() => Future<void>.delayed(const Duration(milliseconds: 30));

RealtimeConfig _usableConfig({Duration expiresIn = const Duration(hours: 1)}) {
  return RealtimeConfig(
    enabled: true,
    token: 'socket-token',
    url: 'https://socket.example.com',
    path: '/socket.io',
    expiresAt: DateTime.now().add(expiresIn),
    rooms: const ['user.6'],
  );
}

MessageModel _message(int id, {String text = 'message'}) {
  return MessageModel(
    id: id,
    message: text,
    isAdmin: id.isEven,
    createdAt: '2026-12-04 16:10:00',
  );
}

TicketMessagesPage _page(
  List<int> ids, {
  int? latest,
  int? oldest,
  bool hasMore = false,
  String status = 'open',
}) {
  return TicketMessagesPage(
    messages: ids.map(_message).toList(),
    ticketId: 15,
    ticketStatus: status,
    hasMore: hasMore,
    oldestId: oldest ?? (ids.isEmpty ? null : ids.first),
    latestId: latest ?? (ids.isEmpty ? null : ids.last),
  );
}

class _ConfigProvider implements RealtimeTokenProvider {
  _ConfigProvider(this.config);

  final RealtimeConfig config;
  int calls = 0;

  static _GatedConfig gated() {
    final completer = Completer<RealtimeConfig>();
    return _GatedConfig(_AwaitingProvider(completer.future), completer);
  }

  @override
  Future<RealtimeConfig> fetchConfig() async {
    calls++;
    return config;
  }
}

class _GatedConfig {
  _GatedConfig(this.provider, this.completer);
  final _AwaitingProvider provider;
  final Completer<RealtimeConfig> completer;
}

class _AwaitingProvider implements RealtimeTokenProvider {
  _AwaitingProvider(this._future);
  final Future<RealtimeConfig> _future;
  int calls = 0;

  @override
  Future<RealtimeConfig> fetchConfig() {
    calls++;
    return _future;
  }
}

class _QueueProvider implements RealtimeTokenProvider {
  _QueueProvider(this._configs);
  final List<RealtimeConfig> _configs;
  int calls = 0;

  @override
  Future<RealtimeConfig> fetchConfig() async {
    final config = _configs[calls];
    calls++;
    return config;
  }
}

class _ThrowingProvider implements RealtimeTokenProvider {
  _ThrowingProvider(this.error);
  final Object error;

  @override
  Future<RealtimeConfig> fetchConfig() => Future.error(error);
}

TicketCubit _ticketCubit(_FakeChat source) {
  final socket = SocketService(
    _ConfigProvider(const RealtimeConfig(enabled: false)),
  );
  addTearDown(socket.dispose);
  return TicketCubit(
    ChatRepositoryImpl(chatRemoteDataSource: source),
    socket,
    RealtimeSession(socket),
  );
}

class _FakeChat implements ChatRemoteDataSource {
  final List<TicketMessagesPage> pages = [];
  final List<int?> afterIds = [];
  final List<int?> beforeIds = [];
  List<TicketModel> tickets = const [];
  Completer<void>? hold;
  int calls = 0;
  int refreshes = 0;
  int inFlight = 0;
  int maxInFlight = 0;
  int sent = 0;

  @override
  Future<TicketModel> createTicket({
    required String title,
    required String message,
  }) async => TicketModel(id: 1, title: title);

  @override
  Future<List<TicketModel>> getAllTickets() async {
    refreshes++;
    return tickets;
  }

  @override
  Future<TicketMessagesPage> getMessages({
    required int ticketId,
    int? afterId,
    int? beforeId,
    int limit = 50,
  }) async {
    calls++;
    afterIds.add(afterId);
    beforeIds.add(beforeId);
    inFlight++;
    if (inFlight > maxInFlight) maxInFlight = inFlight;
    final pending = hold;
    if (pending != null) await pending.future;
    inFlight--;
    if (pages.isEmpty) return _page(const [], latest: afterId);
    return pages.removeAt(0);
  }

  @override
  Future<MessageModel> sendMessage({
    required int ticketId,
    required String message,
  }) async {
    sent++;
    return _message(99, text: message);
  }
}
