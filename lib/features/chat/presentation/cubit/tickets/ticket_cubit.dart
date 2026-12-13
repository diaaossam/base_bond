import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bond/core/bloc/helper/base_state.dart';
import 'package:bond/core/services/realtime/realtime_ids.dart';
import 'package:bond/core/services/realtime/realtime_session.dart';
import 'package:bond/core/services/socket.dart';
import 'package:bond/features/chat/data/models/response/ticket_model.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/bloc/helper/either_extensions.dart';
import '../../../data/repositories/chat_repository_impl.dart';

@injectable
class TicketCubit extends Cubit<BaseState<List<TicketModel>>>
    with AsyncHandler<List<TicketModel>> {
  TicketCubit(this.chatRepository, this._socket, this._session)
    : super(BaseState());

  final ChatRepositoryImpl chatRepository;
  final SocketService _socket;
  final RealtimeSession _session;

  StreamSubscription<SocketEvent>? _eventsSub;
  StreamSubscription<SocketConnectionState>? _connectionSub;
  StreamSubscription<String?>? _sessionSub;
  String? _sessionId;
  bool _watching = false;
  bool _foreground = true;
  bool _refreshing = false;
  bool _refreshAgain = false;
  int _epoch = 0;
  bool _wasLive = false;

  Future<void> getAllTickets() async {
    await handleAsync(
      call: () => chatRepository.getAllTickets(),
      onSuccess: (data) => data,
      identifier: 'getTickets',
    );
  }

  Future<TicketModel?> createTicket({
    required String title,
    required String message,
  }) async {
    return handleAsync(
      call: () => chatRepository.createTicket(title: title, message: message),
      onSuccess: (data) {
        final currentTickets = state.data ?? [];
        return [data, ...currentTickets];
      },
      identifier: 'createTicket',
    );
  }

  void watchRealtime() {
    if (_watching) return;
    _watching = true;
    _wasLive = _socket.isConnected;
    _sessionId = _session.sessionId;
    if (_sessionId != null) _listen(_sessionId!);
    _connectionSub = _socket.connectionChanges.listen((connection) {
      final live = connection == SocketConnectionState.connected;
      if (live && !_wasLive && _foreground) {
        unawaited(refreshAuthoritative());
      }
      _wasLive = live;
    });
    _sessionSub = _session.sessions.listen((id) {
      if (id == _sessionId) return;
      _eventsSub?.cancel();
      _sessionId = id;
      if (id != null) _listen(id);
    });
  }

  void onForeground() {
    _foreground = true;
    if (_socket.isConnected) unawaited(refreshAuthoritative());
  }

  void onBackground() {
    _foreground = false;
  }

  Future<void> refreshAuthoritative({int attempt = 0}) async {
    if (!_watching) return;
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    final epoch = _epoch;
    final result = await chatRepository.getAllTickets();
    _refreshing = false;
    if (isClosed || !_watching) return;

    if (epoch != _epoch) {
      _refreshAgain = false;
      if (attempt < 2) await refreshAuthoritative(attempt: attempt + 1);
      return;
    }

    result.fold((_) {}, (tickets) {
      emit(
        state.copyWith(
          status: BaseStatus.success,
          identifier: 'refreshTickets',
          data: tickets,
        ),
      );
    });

    if (_refreshAgain) {
      _refreshAgain = false;
      await refreshAuthoritative();
    }
  }

  void _listen(String sessionId) {
    _eventsSub?.cancel();
    _eventsSub = _socket.eventsFor(sessionId).listen(applySocketEvent);
  }

  void applySocketEvent(SocketEvent event) => _onEvent(event);

  void _onEvent(SocketEvent event) {
    if (isClosed || _session.sessionId != _sessionId) return;
    final ticketId = realtimeId(event.data['ticket_id']);
    if (ticketId == null) return;
    final tickets = List<TicketModel>.from(state.data ?? const []);
    final index = tickets.indexWhere(
      (ticket) => ticket.id?.toInt() == ticketId,
    );
    if (index < 0) {
      unawaited(refreshAuthoritative());
      return;
    }

    final status = event.data['ticket_status']?.toString();
    if (status != null && status.isNotEmpty) {
      tickets[index].status = status;
    }
    if (event.type == SocketEventType.ticketMessageCreated) {
      final ticket = tickets.removeAt(index);
      tickets.insert(0, ticket);
    }
    _epoch++;
    emit(
      state.copyWith(
        status: BaseStatus.success,
        identifier: 'socket',
        data: tickets,
      ),
    );
  }

  @override
  Future<void> close() async {
    _watching = false;
    await _eventsSub?.cancel();
    await _connectionSub?.cancel();
    await _sessionSub?.cancel();
    return super.close();
  }
}
