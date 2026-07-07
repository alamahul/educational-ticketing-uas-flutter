import '../core/api_client.dart';
import '../models/create_order_request.dart';
import '../models/order.dart';

class OrderService {
  final ApiClient _client;

  OrderService(this._client);

  Future<OrderEnvelope> createOrder(CreateOrderRequest request) async {
    final response = await _client.post(
      '/api/v1/orders',
      data: request.toJson(),
    );
    return OrderEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderListEnvelope> getOrders({int page = 1, int perPage = 10}) async {
    final response = await _client.get(
      '/api/v1/orders',
      queryParameters: {'page': page, 'per_page': perPage},
    );
    return OrderListEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderEnvelope> getOrderDetail(int id) async {
    final response = await _client.get('/api/v1/orders/$id');
    return OrderEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderEnvelope> cancelOrder(int id) async {
    final response = await _client.post('/api/v1/orders/$id/cancel');
    return OrderEnvelope.fromJson(response.data as Map<String, dynamic>);
  }
}
