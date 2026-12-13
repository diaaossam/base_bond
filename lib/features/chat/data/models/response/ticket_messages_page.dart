import 'package:bond/core/services/realtime/realtime_ids.dart';

import 'message_model.dart';

class TicketMessagesPage {
  const TicketMessagesPage({
    required this.messages,
    this.ticketId,
    this.ticketStatus,
    this.hasMore = false,
    this.oldestId,
    this.latestId,
  });

  factory TicketMessagesPage.fromResponse(Map<String, dynamic> json) {
    final messages = <MessageModel>[];
    final raw = json['data'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          messages.add(MessageModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};

    return TicketMessagesPage(
      messages: messages,
      ticketId: realtimeId(meta['ticket_id']),
      ticketStatus: _text(meta['ticket_status']),
      hasMore: meta['has_more'] == true,
      oldestId: realtimeId(meta['oldest_id']),
      latestId: realtimeId(meta['latest_id']),
    );
  }

  final List<MessageModel> messages;
  final int? ticketId;
  final String? ticketStatus;
  final bool hasMore;
  final int? oldestId;
  final int? latestId;

  int? get cursorId => latestId ?? _maxId;

  int? get historyId => oldestId ?? _minId;

  int? get _maxId => _extreme((current, id) => current == null || id > current);

  int? get _minId => _extreme((current, id) => current == null || id < current);

  int? _extreme(bool Function(int? current, int id) pick) {
    int? selected;
    for (final message in messages) {
      final id = message.id?.toInt();
      if (id == null) continue;
      if (pick(selected, id)) selected = id;
    }
    return selected;
  }
}

String? _text(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty || text == 'null') return null;
  return text;
}
