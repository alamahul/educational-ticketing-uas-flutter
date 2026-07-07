import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:tiketing_app/models/ticket_list_item.dart';
import 'package:tiketing_app/screens/ticket_list_screen.dart';
import 'package:tiketing_app/widgets/ticket_card.dart';
import '../utils/mock_services.dart';

void main() {
  testWidgets('TicketListScreen loads and displays tickets', (WidgetTester tester) async {
    final mockService = MockTicketService();

    final tickets = [
      TicketListItem(
        id: 1,
        ticketCode: 'TKT-001',
        status: 'active',
        event: TicketEventSummary(
          id: 1,
          title: 'Concert',
          venueName: 'Stadion',
          city: 'Jakarta',
          eventAt: DateTime(2025, 12, 31, 20, 0),
        ),
      ),
    ];

    when(() => mockService.getTickets()).thenAnswer((_) async => makeTicketListEnvelope(tickets: tickets));

    await tester.pumpWidget(
      MaterialApp(
        home: TicketListScreen(ticketService: mockService),
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    verify(() => mockService.getTickets()).called(1);
    expect(find.byType(TicketCard), findsOneWidget);
    expect(find.text('TKT-001'), findsOneWidget);
  });
}