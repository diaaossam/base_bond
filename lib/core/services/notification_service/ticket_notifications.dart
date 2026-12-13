import 'package:bond/config/router/app_router.dart';
import 'package:bond/config/router/app_router.gr.dart';
import 'package:bond/core/services/realtime/realtime_ids.dart';
import 'package:bond/features/chat/data/models/response/ticket_model.dart';

/// Tracks the ticket conversation currently on screen so a push for a message
/// that is already shown is not presented again.
class TicketPresence {
  static int? ticketId;
  static final Set<int> messageIds = {};

  static void bind(int id, Iterable<int> ids) {
    ticketId = id;
    messageIds
      ..clear()
      ..addAll(ids);
  }

  static void clear(int id) {
    if (ticketId != id) return;
    ticketId = null;
    messageIds.clear();
  }

  static bool showsMessage(int id, int? messageId) {
    if (ticketId != id || messageId == null) return false;
    return messageIds.contains(messageId);
  }
}

class TicketPush {
  const TicketPush({required this.ticketId, this.messageId});

  final int ticketId;
  final int? messageId;

  static TicketPush? parse(Map<dynamic, dynamic>? data) {
    if (data == null || data.isEmpty) return null;
    final type = _text(
      data['redirect_type'] ?? data['type'] ?? data['notification_type'],
    )?.toLowerCase();
    if (type == 'chat' || type == 'chat_message') return null;

    final ticketId =
        realtimeId(data['ticket_id']) ??
        (type == 'ticket' ? realtimeId(data['redirect_id']) : null);
    final isTicket =
        type == 'ticket' ||
        type == 'ticket_replied' ||
        data.containsKey('ticket_id');
    if (!isTicket || ticketId == null || ticketId <= 0) return null;
    return TicketPush(ticketId: ticketId, messageId: realtimeId(data['message_id']));
  }
}

class TicketNotifications {
  static int? _pendingTicketId;
  static int? _lastTicketId;
  static DateTime? _lastOpenedAt;

  /// Test hook so navigation can be asserted without a router.
  static void Function(int ticketId)? debugOpen;

  static void debugReset() {
    debugOpen = null;
    _pendingTicketId = null;
    _lastTicketId = null;
    _lastOpenedAt = null;
    TicketPresence.ticketId = null;
    TicketPresence.messageIds.clear();
  }

  static bool shouldSuppressForeground(Map<dynamic, dynamic>? data) {
    final push = TicketPush.parse(data);
    if (push == null) return false;
    return TicketPresence.showsMessage(push.ticketId, push.messageId);
  }

  static void remember(Map<dynamic, dynamic>? data) {
    final push = TicketPush.parse(data);
    if (push == null) return;
    _pendingTicketId = push.ticketId;
  }

  static void openFromData(Map<dynamic, dynamic>? data) {
    final push = TicketPush.parse(data);
    if (push == null) return;
    openTicket(push.ticketId);
  }

  static void flush() {
    final ticketId = _pendingTicketId;
    if (ticketId == null) return;
    final router = AppRouterHost.current;
    if (debugOpen == null &&
        (router == null || router.current.name == SplashRoute.name)) {
      return;
    }
    _pendingTicketId = null;
    openTicket(ticketId);
  }

  static void openTicket(int ticketId) {
    if (ticketId <= 0) return;
    final now = DateTime.now();
    if (_lastTicketId == ticketId &&
        _lastOpenedAt != null &&
        now.difference(_lastOpenedAt!) < const Duration(seconds: 1)) {
      return;
    }

    final router = AppRouterHost.current;
    final alreadyOpen =
        router?.current.name == ChatMessagesRoute.name &&
        TicketPresence.ticketId == ticketId;
    if (alreadyOpen) {
      _lastTicketId = ticketId;
      _lastOpenedAt = now;
      return;
    }

    _lastTicketId = ticketId;
    _lastOpenedAt = now;
    if (debugOpen != null) {
      debugOpen!(ticketId);
      return;
    }
    if (router == null) {
      _pendingTicketId = ticketId;
      return;
    }
    router.push(ChatMessagesRoute(ticketModel: TicketModel(id: ticketId)));
  }
}

String? _text(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}
