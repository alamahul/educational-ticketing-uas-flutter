import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tiketing_app/models/user.dart';
import 'package:tiketing_app/providers/auth_provider.dart';
import 'package:tiketing_app/screens/profile_screen.dart';
import '../utils/fakes.dart';

void main() {
  testWidgets('ProfileScreen shows user info when logged in', (WidgetTester tester) async {
    final user = User(
      id: 1,
      name: 'Test User',
      email: 'test@example.com',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: FakeAuthProvider(user: user),
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
  });
}
