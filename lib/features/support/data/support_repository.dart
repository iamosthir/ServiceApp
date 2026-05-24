import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';
import 'models/ticket_model.dart';
import 'models/ticket_reply_model.dart';

/// Custom response for ticket list.
class TicketsResponse {
  final List<TicketModel> tickets;
  final PaginationMeta meta;

  const TicketsResponse({required this.tickets, required this.meta});
}

class SupportRepository extends BaseRepository {
  SupportRepository(super.dio);

  /// `GET /support-tickets` — paginated list with optional status filter.
  Future<Result<TicketsResponse>> listTickets({
    String? status,
    int page = 1,
    int perPage = 15,
  }) {
    return get<TicketsResponse>(
      ApiEndpoints.supportTickets.list,
      queryParameters: {
        if (status != null) 'status': status,
        'page': page,
        'per_page': perPage,
      },
      mapper: (json) {
        final map = json as Map<String, dynamic>;
        final rawList = map['tickets'] as List? ?? [];
        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(TicketModel.fromJson)
            .toList();

        final metaJson = map['meta'] is Map<String, dynamic>
            ? map['meta'] as Map<String, dynamic>
            : map;

        return TicketsResponse(
          tickets: items,
          meta: PaginationMeta.fromJson(metaJson),
        );
      },
    );
  }

  /// `POST /support-tickets` — create a new ticket.
  Future<Result<TicketModel>> createTicket({
    required String subject,
    required String description,
    required String priority,
    int? serviceRequestId,
  }) {
    return post<TicketModel>(
      ApiEndpoints.supportTickets.create,
      data: {
        'subject': subject,
        'description': description,
        'priority': priority,
        if (serviceRequestId != null) 'service_request_id': serviceRequestId,
      },
      mapper: (json) => TicketModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /support-tickets/{uuid}` — ticket detail with replies.
  Future<Result<TicketModel>> getTicket(String uuid) {
    return get<TicketModel>(
      ApiEndpoints.supportTickets.detail(uuid),
      mapper: (json) => TicketModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /support-tickets/{uuid}/replies` — reply to a ticket.
  Future<Result<TicketReplyModel>> replyToTicket({
    required String uuid,
    required String body,
  }) {
    return post<TicketReplyModel>(
      ApiEndpoints.supportTickets.reply(uuid),
      data: {
        'body': body,
        'attachment': null,
      },
      mapper: (json) =>
          TicketReplyModel.fromJson(json as Map<String, dynamic>),
    );
  }
}

final supportRepositoryProvider = Provider<SupportRepository>((ref) {
  return SupportRepository(ref.watch(dioProvider));
});
