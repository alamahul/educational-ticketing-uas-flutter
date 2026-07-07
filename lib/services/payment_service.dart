import '../core/api_client.dart';
import '../models/pay_order_request.dart';
import '../models/pay_order_result.dart';

class PaymentService {
  final ApiClient _client;

  PaymentService(this._client);

  Future<PayOrderEnvelope> payOrder(int orderId, PayOrderRequest request) async {
    final response = await _client.post(
      '/api/v1/orders/$orderId/pay',
      data: request.toJson(),
    );
    return PayOrderEnvelope.fromJson(response.data as Map<String, dynamic>);
  }
}
