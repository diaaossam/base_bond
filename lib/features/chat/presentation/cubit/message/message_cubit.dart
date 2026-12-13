import 'dart:async';

import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/bloc/helper/either_extensions.dart';
import 'package:bond/core/services/notification_service/ticket_notifications.dart';
import 'package:bond/core/services/realtime/realtime_ids.dart';
import 'package:bond/core/services/realtime/realtime_session.dart';
import 'package:bond/core/services/socket.dart';
import 'package:bond/features/chat/data/models/response/message_model.dart';
import 'package:bond/features/chat/data/models/response/ticket_messages_page.dart';
import 'package:bond/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'ticket_conversation.dart';
import 'ticket_polling.dart';
import 'ticket_thread.dart';

@injectable
class MessageCubit extends Cubit<BaseState<TicketConversation>>
    with AsyncHandler<TicketConversation> {
  MessageCubit(this._repository, this._socket, this._session)
    : super(BaseState());

  final ChatRepositoryImpl _repository;
  final SocketService _socket;
  final RealtimeSession _session;
  final TicketPolling _poll = TicketPolling();

  /// Pages fetched in one REST burst. A limited burst resumes from the cursor.
  static int catchUpPageLimit = 20;

  TicketThread? _thread;
  StreamSubscription<SocketEvent>? _eventsSub;
  StreamSubscription<SocketConnectionState>? _connectionSub;
  StreamSubscription<String?>? _sessionSub;
  final List<SocketEvent> _pending = [];

  SocketConnectionState _connection = SocketConnectionState.disconnected;
  String? _sessionId;
  String? _ticketNumber;
  int _op = 0;
  int _ownSendToken = 0;
  bool _opened = false;
  bool _live = false;
  bool _foreground = true;
  bool _loadingOlder = false;
  bool _catchingUp = false;
  bool _catchUpAgain = false;

  Future<void> open({
    required int ticketId,
    String? status,
    String? ticketNumber,
  }) async {
    if (_opened && _thread?.ticketId == ticketId) return;
    await _release();
    _opened = true;
    _foreground = true;
    _thread = TicketThread(ticketId: ticketId, status: status);
    _ticketNumber = ticketNumber;
    _connection = _socket.state;
    _bindSocket();
    await _loadInitial();
  }

  void onForeground() {
    if (!_opened) return;
    _foreground = true;
    _syncPolling();
    unawaited(catchUp());
  }

  void onBackground() {
    _foreground = false;
    _syncPolling();
  }

  Future<void> retry() {
    if (state.data == null) return _loadInitial();
    return catchUp();
  }

  Future<void> loadOlder() async {
    final thread = _thread;
    final beforeId = thread?.oldestId;
    if (thread == null ||
        !thread.hasOlder ||
        _loadingOlder ||
        beforeId == null) {
      return;
    }

    _loadingOlder = true;
    _publish(identifier: 'loadOlder');
    final op = _op;
    final epoch = thread.captureStatusEpoch();
    final result = await _repository.getMessages(
      ticketId: thread.ticketId,
      beforeId: beforeId,
    );
    if (!_current(op)) return;

    result.fold((_) {}, (page) {
      thread.applyOlderPage(page, beforeId);
      thread.applyRestStatus(page.ticketStatus, epoch);
    });
    _loadingOlder = false;
    if (!_current(op)) return;
    _publish(identifier: 'loadOlder');
  }

  Future<void> catchUp() async {
    final thread = _thread;
    if (!_opened || thread == null || !thread.cursorReady) return;
    if (_catchingUp) {
      _catchUpAgain = true;
      return;
    }

    _catchingUp = true;
    final op = _op;
    try {
      while (_current(op)) {
        final result = await catchUpTicketMessages(
          thread: thread,
          isCancelled: () => !_current(op),
          fetch: (afterId) => _fetchPage(thread.ticketId, afterId: afterId),
          maxPages: catchUpPageLimit,
        );
        if (result != TicketCatchUpResult.limited) break;
      }
    } catch (_) {
      // Keep the messages already on screen. The next poll or reconnect retries.
    } finally {
      _catchingUp = false;
    }

    if (_current(op)) _publish(identifier: 'catchUp');
    if (_catchUpAgain && _current(op)) {
      _catchUpAgain = false;
      await catchUp();
    }
  }

  /// Sends through REST. A failed request stays in the composer for a manual retry.
  Future<bool> sendMessage({
    required int ticketId,
    required String message,
  }) async {
    final text = message.trim();
    if (text.isEmpty || _thread?.isClosed == true) return false;

    final sent = await handleAsync<MessageModel>(
      call: () => _repository.sendMessage(ticketId: ticketId, message: text),
      identifier: 'sendMessage',
      onSuccess: (data) {
        _thread?.merge([data]);
        _ownSendToken++;
        return _view();
      },
    );
    if (sent != null) _syncPresence();
    return sent != null;
  }

  Future<void> _loadInitial() async {
    final thread = _thread;
    if (thread == null) return;
    final op = ++_op;
    _live = false;
    emit(
      state.copyWith(status: BaseStatus.loading, identifier: 'loadMessages'),
    );

    final TicketMessagesPage page;
    try {
      page = await _fetchPage(thread.ticketId);
    } catch (_) {
      if (_current(op)) {
        emit(
          state.copyWith(
            status: BaseStatus.failure,
            identifier: 'loadMessages',
          ),
        );
      }
      return;
    }
    if (!_current(op)) return;

    final epoch = thread.captureStatusEpoch();
    thread.merge(page.messages);
    thread.applyRestStatus(page.ticketStatus, epoch);
    // The first page is the current window. has_more means older history.
    thread.hasOlder = page.hasMore;
    thread.advanceCursor(page.cursorId);

    _drain();
    _publish(status: BaseStatus.success, identifier: 'loadMessages');
    _syncPolling();
    if (_socket.state == SocketConnectionState.connected) {
      await catchUp();
    }
  }

  Future<TicketMessagesPage> _fetchPage(
    int ticketId, {
    int? afterId,
    int? beforeId,
  }) async {
    final result = await _repository.getMessages(
      ticketId: ticketId,
      afterId: afterId,
      beforeId: beforeId,
    );
    return result.fold((failure) => throw failure, (page) => page);
  }

  void _bindSocket() {
    _connectionSub = _socket.connectionChanges.listen((state) {
      _connection = state;
      if (_live) _publish(identifier: 'connection');
      _syncPolling();
      if (state == SocketConnectionState.connected) unawaited(catchUp());
    });
    _sessionSub = _session.sessions.listen((id) {
      if (id == _sessionId) return;
      _eventsSub?.cancel();
      _sessionId = id;
      _pending.clear();
      if (id == null) {
        _syncPolling();
        return;
      }
      _listen(id);
      unawaited(catchUp());
    });
    final sessionId = _session.sessionId;
    _sessionId = sessionId;
    if (sessionId != null) _listen(sessionId);
  }

  void _listen(String sessionId) {
    _eventsSub?.cancel();
    _eventsSub = _socket.eventsFor(sessionId).listen((event) {
      if (_session.sessionId != sessionId) return;
      if (!_live) {
        _pending.add(event);
        return;
      }
      _apply(event);
    });
  }

  void _drain() {
    final pending = List<SocketEvent>.of(_pending);
    _pending.clear();
    _thread?.cursorReady = true;
    _live = true;
    for (final event in pending) {
      _apply(event, publish: false);
    }
  }

  void _apply(SocketEvent event, {bool publish = true}) {
    final thread = _thread;
    if (thread == null) return;
    if (realtimeId(event.data['ticket_id']) != thread.ticketId) return;

    if (event.type == SocketEventType.ticketStatusChanged) {
      thread.applySocketStatus(event.data['ticket_status']?.toString());
      _rememberNumber(event.data['ticket_number']);
      if (publish) _publish(identifier: 'socket');
      return;
    }

    final raw = event.data['message'];
    if (raw is Map) {
      thread.merge([MessageModel.fromJson(Map<String, dynamic>.from(raw))]);
    }
    thread.applySocketStatus(event.data['ticket_status']?.toString());
    _rememberNumber(event.data['ticket_number']);
    if (publish) _publish(identifier: 'socket');
  }

  void _rememberNumber(dynamic value) {
    final number = value?.toString().trim();
    if (number == null || number.isEmpty) return;
    _ticketNumber = number;
  }

  void _syncPolling() {
    final live = _connection == SocketConnectionState.connected;
    _poll.update(
      enabled:
          _opened &&
          _foreground &&
          _sessionId != null &&
          !live &&
          _thread?.cursorReady == true,
      onTick: catchUp,
    );
  }

  void _publish({BaseStatus? status, String? identifier}) {
    if (isClosed || !_opened) return;
    _syncPresence();
    emit(
      BaseState(
        status: status ?? BaseStatus.success,
        identifier: identifier ?? state.identifier,
        data: _view(),
      ),
    );
  }

  TicketConversation _view() {
    final thread = _thread;
    return TicketConversation(
      messages: List<MessageModel>.unmodifiable(thread?.messages ?? const []),
      status: thread?.status,
      ticketNumber: _ticketNumber,
      hasOlder: thread?.hasOlder ?? false,
      loadingOlder: _loadingOlder,
      connection: _connection,
      ownSendToken: _ownSendToken,
    );
  }

  void _syncPresence() {
    final thread = _thread;
    if (thread == null) return;
    TicketPresence.bind(
      thread.ticketId,
      thread.messages.map((message) => message.id?.toInt()).whereType<int>(),
    );
  }

  bool _current(int op) => _opened && !isClosed && op == _op;

  Future<void> _release() async {
    _op++;
    _opened = false;
    _live = false;
    _poll.stop();
    _pending.clear();
    _catchingUp = false;
    _catchUpAgain = false;
    _loadingOlder = false;
    await _eventsSub?.cancel();
    await _connectionSub?.cancel();
    await _sessionSub?.cancel();
    _eventsSub = null;
    _connectionSub = null;
    _sessionSub = null;
    final ticketId = _thread?.ticketId;
    if (ticketId != null) TicketPresence.clear(ticketId);
  }

  @override
  Future<void> close() async {
    await _release();
    return super.close();
  }
}
