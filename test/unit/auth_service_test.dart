import 'package:flutter_test/flutter_test.dart';
import 'package:tiketing_app/core/api_client.dart';
import 'package:tiketing_app/services/auth_service.dart';

void main() {
  test('AuthService can be instantiated', () {
    final client = ApiClient();
    final service = AuthService(client);
    expect(service, isNotNull);
  });
}
