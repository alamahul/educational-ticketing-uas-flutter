import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:tiketing_app/models/order.dart';
import 'package:tiketing_app/screens/order_list_screen.dart';
import 'package:tiketing_app/widgets/order_card.dart';
import '../utils/mock_services.dart';

void main() {
  testWidgets('OrderListScreen loads and displays orders', (WidgetTester tester) async {
    final mockService = MockOrderService();

    final orders = [
      Order(
        id: 1,
        orderCode: 'ORD-001',
        status: 'paid',
        totalAmount: 250000,
        expiredAt: DateTime(2025, 12, 31, 23, 59),
        createdAt: DateTime(2025, 6, 20),
        items: [],
      ),
    ];

    when(() => mockService.getOrders(page: any(named: 'page'), perPage: any(named: 'perPage')))
        .thenAnswer((_) async => makeOrderListEnvelope(orders: orders));

    await tester.pumpWidget(
      MaterialApp(
        home: OrderListScreen(orderService: mockService),
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    verify(() => mockService.getOrders(page: any(named: 'page'), perPage: any(named: 'perPage')))
        .called(1);
    expect(find.byType(OrderCard), findsOneWidget);
    expect(find.text('ORD-001'), findsOneWidget);
  });
}