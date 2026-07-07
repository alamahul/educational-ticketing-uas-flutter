import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tiketing_app/providers/auth_provider.dart';
import 'package:tiketing_app/screens/register_screen.dart';
import '../utils/fakes.dart';

void main() {
  testWidgets('RegisterScreen builds and shows fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthProvider>.value(
        value: FakeAuthProvider(),
        child: const MaterialApp(home: RegisterScreen()),
      ),
    );

    expect(find.text('Register'), findsWidgets);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
