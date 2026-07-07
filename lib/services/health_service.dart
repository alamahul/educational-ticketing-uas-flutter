import '../core/api_client.dart';
import '../models/health_response.dart';

class HealthService {
  final ApiClient _client;

  HealthService(this._client);

  Future<HealthResponse> check() async {
    final response = await _client.get('/health');
    return HealthResponse.fromJson(response.data as Map<String, dynamic>);
  }
}
