import 'package:bond/features/chat/data/models/response/message_model.dart';
import 'package:bond/features/chat/data/models/response/ticket_messages_page.dart';

/// In-memory ticket conversation.
///
/// [restCursor] moves only when a REST page reports a newer `latest_id`.
/// Socket messages are merged for display and never advance that cursor, so a
/// newer live event cannot hide messages the catch-up has not fetched yet.
class TicketThread {
  TicketThread({required this.ticketId, this.status});

  final int ticketId;
  final List<MessageModel> messages = [];

  String? status;
  int? restCursor;
  bool hasOlder = false;
  bool cursorReady = false;
  int _statusEpoch = 0;

  bool get isClosed => status?.trim().toLowerCase() == 'closed';

  int captureStatusEpoch() => _statusEpoch;

  bool contains(int id) => messages.any((message) => message.id?.toInt() == id);

  int? get oldestId {
    if (messages.isEmpty) return null;
    return messages.first.id?.toInt();
  }

  /// Returns true when at least one new id was inserted.
  bool merge(Iterable<MessageModel> incoming) {
    var inserted = false;
    for (final message in incoming) {
      final id = message.id?.toInt();
      if (id == null) continue;
      final index = messages.indexWhere((item) => item.id?.toInt() == id);
      if (index >= 0) {
        messages[index] = message;
        continue;
      }
      messages.add(message);
      inserted = true;
    }
    if (messages.length > 1) {
      messages.sort((a, b) => (a.id?.toInt() ?? 0).compareTo(b.id?.toInt() ?? 0));
    }
    return inserted;
  }

  void applySocketStatus(String? value) {
    final normalized = _statusText(value);
    if (normalized == null || normalized == status) return;
    _statusEpoch++;
    status = normalized;
  }

  void applyRestStatus(String? value, int epoch) {
    final normalized = _statusText(value);
    if (normalized == null || epoch != _statusEpoch) return;
    status = normalized;
  }

  /// Moves the REST cursor forward. A missing or non-increasing id does not move it.
  bool advanceCursor(int? latestId) {
    if (latestId == null) return false;
    if (restCursor != null && latestId <= restCursor!) return false;
    restCursor = latestId;
    cursorReady = true;
    return true;
  }

  void applyOlderPage(TicketMessagesPage page, int beforeId) {
    merge(page.messages);
    final oldest = page.historyId;
    if (oldest == null || oldest >= beforeId) {
      hasOlder = false;
      return;
    }
    hasOlder = page.hasMore;
  }
}

String? _statusText(String? value) {
  final text = value?.trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

/// Walks `after_id` pages until the server has no newer messages.
///
/// Stops when the cursor does not advance, the caller cancels, or [maxPages]
/// is reached.
Future<TicketCatchUpResult> catchUpTicketMessages({
  required TicketThread thread,
  required Future<TicketMessagesPage> Function(int afterId) fetch,
  required bool Function() isCancelled,
  int maxPages = 20,
}) async {
  var pages = 0;
  while (pages < maxPages) {
    if (isCancelled()) return TicketCatchUpResult.cancelled;
    pages++;
    final afterId = thread.restCursor ?? 0;
    final epoch = thread.captureStatusEpoch();
    final page = await fetch(afterId);
    if (isCancelled()) return TicketCatchUpResult.cancelled;
    thread.merge(page.messages);
    thread.applyRestStatus(page.ticketStatus, epoch);
    final advanced = thread.advanceCursor(page.cursorId);
    if (!advanced || !page.hasMore) {
      return advanced ? TicketCatchUpResult.done : TicketCatchUpResult.stalled;
    }
  }
  return TicketCatchUpResult.limited;
}

enum TicketCatchUpResult { done, stalled, cancelled, limited }
