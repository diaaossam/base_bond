import 'package:bond/core/services/realtime/realtime_ids.dart';
import 'notification_payload.dart';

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
    final redirect = notificationText(data['redirect_type'])?.toLowerCase();
    final type = notificationText(
      data['type'] ?? data['notification_type'],
    )?.toLowerCase();
    if (type == 'chat' || type == 'chat_message') return null;
    if (redirect != null && redirect != 'ticket') return null;

    final ticketId =
        notificationResourceId(data['redirect_id']) ??
        notificationResourceId(data['ticket_id']);
    final isTicket =
        redirect == 'ticket' ||
        type == 'ticket_replied' ||
        type == 'ticket_status_changed' ||
        data.containsKey('ticket_id');
    if (!isTicket || ticketId == null) return null;
    return TicketPush(
      ticketId: ticketId,
      messageId: realtimeId(data['message_id']),
    );
  }
}

class TicketNotifications {
  static bool shouldSuppressForeground(Map<dynamic, dynamic>? data) {
    final push = TicketPush.parse(data);
    if (push == null) return false;
    return TicketPresence.showsMessage(push.ticketId, push.messageId);
  }
}
