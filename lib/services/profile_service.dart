import '../core/api_client.dart';
import '../models/update_profile_request.dart';
import '../models/user.dart';

class ProfileService {
  final ApiClient _client;

  ProfileService(this._client);

  Future<User> getProfile() async {
    final response = await _client.get('/api/v1/me');
    final data = response.data as Map<String, dynamic>;
    return User.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<User> updateProfile(UpdateProfileRequest request) async {
    final response = await _client.patch(
      '/api/v1/me',
      data: request.toJson(),
    );
    final data = response.data as Map<String, dynamic>;
    return User.fromJson(data['data'] as Map<String, dynamic>);
  }
}
