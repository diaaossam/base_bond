import 'package:bond/core/services/api/converters_helper.dart';
import 'package:bond/core/services/api/end_points.dart';
import 'package:bond/features/chat/data/models/response/ticket_messages_page.dart';
import 'package:bond/features/chat/data/ticket_message_query.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/services/api/dio_consumer.dart';
import '../models/response/ticket_model.dart';
import '../models/response/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<TicketModel>> getAllTickets();

  Future<TicketModel> createTicket({
    required String title,
    required String message,
  });

  Future<TicketMessagesPage> getMessages({
    required int ticketId,
    int? afterId,
    int? beforeId,
    int limit = 50,
  });

  Future<MessageModel> sendMessage({
    required int ticketId,
    required String message,
  });
}

@Injectable(as: ChatRemoteDataSource)
class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final DioConsumer dioConsumer;

  ChatRemoteDataSourceImpl({required this.dioConsumer});

  @override
  Future<List<TicketModel>> getAllTickets() async {
    return await dioConsumer
        .get<List<TicketModel>>(EndPoints.tickets)
        .execute(
          (json) => ConvertersHelper.fromJsonList<TicketModel>(
            json,
            (item) => TicketModel.fromJson(item),
          ),
        );
  }

  @override
  Future<TicketModel> createTicket({
    required String title,
    required String message,
  }) async {
    return await dioConsumer
        .post<TicketModel>(
          EndPoints.tickets,
          data: {'title': title, 'message': message},
        )
        .execute(
          (json) => ConvertersHelper.fromJson<TicketModel>(
            json,
            (item) => TicketModel.fromJson(item),
          ),
        );
  }

  @override
  Future<TicketMessagesPage> getMessages({
    required int ticketId,
    int? afterId,
    int? beforeId,
    int limit = 50,
  }) async {
    final response = await dioConsumer
        .get<TicketMessagesPage>(
          EndPoints.ticketMessages(ticketId),
          params: ticketMessageQuery(
            afterId: afterId,
            beforeId: beforeId,
            limit: limit,
          ),
        )
        .factory(TicketMessagesPage.fromResponse)
        .execute();
    return response as TicketMessagesPage;
  }

  @override
  Future<MessageModel> sendMessage({
    required int ticketId,
    required String message,
  }) async {
    return await dioConsumer
        .post<MessageModel>(
          EndPoints.ticketMessages(ticketId),
          data: {'message': message},
        )
        .execute(
          (json) => ConvertersHelper.fromJson<MessageModel>(
            json,
            (item) => MessageModel.fromJson(item),
          ),
        );
  }
}






