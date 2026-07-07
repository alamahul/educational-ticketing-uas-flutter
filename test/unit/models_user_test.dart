import 'package:flutter_test/flutter_test.dart';
import 'package:tiketing_app/models/user.dart';

void main() {
  test('User.fromJson parses correctly', () {
    final json = {
      'id': 1,
      'name': 'Alice',
      'email': 'alice@example.com',
      'created_at': '2020-01-01T00:00:00.000Z',
      'updated_at': '2020-01-01T00:00:00.000Z',
    };

    final user = User.fromJson(json);
    expect(user.id, 1);
    expect(user.name, 'Alice');
    expect(user.email, 'alice@example.com');
  });
}
