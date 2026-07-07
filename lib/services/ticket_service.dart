import '../core/api_client.dart';
import '../models/ticket_detail.dart';
import '../models/ticket_list_item.dart';

class TicketService {
  final ApiClient _client;

  TicketService(this._client);

  Future<TicketListEnvelope> getTickets() async {
    final response = await _client.get('/api/v1/tickets');
    return TicketListEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TicketDetailEnvelope> getTicketDetail(int id) async {
    final response = await _client.get('/api/v1/tickets/$id');
    return TicketDetailEnvelope.fromJson(response.data as Map<String, dynamic>);
  }
}
