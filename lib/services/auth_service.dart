import '../core/api_client.dart';
import '../models/auth_result.dart';
import '../models/login_request.dart';
import '../models/null_envelope.dart';
import '../models/register_request.dart';

class AuthService {
  final ApiClient _client;

  AuthService(this._client);

  Future<AuthEnvelope> register(RegisterRequest request) async {
    final response = await _client.post(
      '/api/v1/auth/register',
      data: request.toJson(),
    );
    return AuthEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthEnvelope> login(LoginRequest request) async {
    final response = await _client.post(
      '/api/v1/auth/login',
      data: request.toJson(),
    );
    return AuthEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<NullEnvelope> logout() async {
    final response = await _client.post('/api/v1/auth/logout');
    return NullEnvelope.fromJson(response.data as Map<String, dynamic>);
  }
}
