import 'package:bond/core/services/socket.dart';
import 'package:bond/features/chat/data/models/response/message_model.dart';
import 'package:equatable/equatable.dart';

class TicketConversation extends Equatable {
  const TicketConversation({
    this.messages = const [],
    this.status,
    this.ticketNumber,
    this.hasOlder = false,
    this.loadingOlder = false,
    this.connection = SocketConnectionState.disconnected,
    this.ownSendToken = 0,
  });

  final List<MessageModel> messages;
  final String? status;
  final String? ticketNumber;
  final bool hasOlder;
  final bool loadingOlder;
  final SocketConnectionState connection;
  final int ownSendToken;

  bool get isClosed => status?.trim().toLowerCase() == 'closed';

  bool get isLive => connection == SocketConnectionState.connected;

  @override
  List<Object?> get props => [
    messages,
    status,
    ticketNumber,
    hasOlder,
    loadingOlder,
    connection,
    ownSendToken,
  ];
}
